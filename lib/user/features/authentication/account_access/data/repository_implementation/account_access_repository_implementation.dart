import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/models/oauth_transaction_model.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class AccountAccessRepositoryImplementation
    implements AccountAccessRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final LocalDataSourceAbstraction localDataSourceAbstraction;
  final SupabaseRestConfiguration configuration;

  AccountAccessRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.localDataSourceAbstraction,
    required this.configuration,
  });

  @override
  Future<Either<Failure, String?>> getRememberedEmail() =>
      localDataSourceAbstraction.getRememberedEmail();

  @override
  Future<Either<Failure, Unit>> setRememberedEmail({required String? email}) =>
      localDataSourceAbstraction.setRememberedEmail(email: email);

  @override
  Future<Either<Failure, VerificationChallengeEntity>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await remoteDataSourceAbstraction
        .signUpWithEmail(
          email: email.trim().toLowerCase(),
          password: password,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected email-signup failure'),
        ),
      );
    }

    return Right(
      VerificationChallengeEntity(
        recipient: email.trim().toLowerCase(),
        purpose: VerificationPurpose.emailSignUp,
        countryCode: null,
        countryKey: null,
      ),
    );
  }

  @override
  Future<Either<Failure, VerificationChallengeEntity>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> initialResult =
        await remoteDataSourceAbstraction.requestPhoneOtp(
          phone: phone,
          createUser: createUser,
          countryCode: countryCode,
          countryKey: countryKey,
          cancelToken: cancelToken,
        );
    Either<Failure, Unit> result = initialResult;
    if (initialResult.isLeft()) {
      final Failure failure = initialResult.swap().getOrElse(
        () => throw StateError('Expected phone OTP request failure'),
      );
      if (!createUser || failure is! PhoneAlreadyInUseFailure) {
        return Left(failure);
      }

      result = await remoteDataSourceAbstraction.requestPhoneOtp(
        phone: phone,
        createUser: false,
        countryCode: countryCode,
        countryKey: countryKey,
        cancelToken: cancelToken,
      );
    }
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected phone OTP request failure'),
        ),
      );
    }

    return Right(
      VerificationChallengeEntity(
        recipient: phone,
        purpose: VerificationPurpose.phoneAccess,
        countryCode: countryCode,
        countryKey: countryKey,
      ),
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.signInWithEmailPassword(
    email: email.trim().toLowerCase(),
    password: password,
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.verifyCode(
    challenge: challenge,
    code: code.trim(),
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.resendCode(
    challenge: challenge,
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, OAuthAuthorizationRequestEntity>> startOAuthSignIn({
    required OAuthProvider provider,
    required String redirectUri,
  }) async {
    if (!configuration.isConfigured) {
      return Left(
        InvalidArgumentFailure(
          message: 'OAuth sign-in is not configured for this build',
          rawError: StateError('Supabase URL or publishable key is missing'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Random secureRandom = Random.secure();
    final List<int> verifierBytes = [];
    final List<int> stateBytes = [];
    for (int byteIndex = 0; byteIndex < 48; byteIndex++) {
      verifierBytes.add(secureRandom.nextInt(256));
    }
    for (int byteIndex = 0; byteIndex < 32; byteIndex++) {
      stateBytes.add(secureRandom.nextInt(256));
    }
    final String codeVerifier = base64Url
        .encode(verifierBytes)
        .replaceAll('=', '');
    final String state = base64Url.encode(stateBytes).replaceAll('=', '');
    final String codeChallenge = base64Url
        .encode(sha256.convert(utf8.encode(codeVerifier)).bytes)
        .replaceAll('=', '');

    final Either<Failure, Unit> saveResult = await localDataSourceAbstraction
        .saveOAuthTransaction(
          transaction: OAuthTransactionModel(
            codeVerifier: codeVerifier,
            state: state,
          ),
        );
    if (saveResult.isLeft()) {
      return Left(
        saveResult.swap().getOrElse(
          () => throw StateError('Expected OAuth transaction storage failure'),
        ),
      );
    }

    final Uri authorizationUri = remoteDataSourceAbstraction
        .createOAuthAuthorizationUri(
          provider: provider,
          redirectUri: redirectUri,
          codeChallenge: codeChallenge,
          state: state,
        );
    return Right(
      OAuthAuthorizationRequestEntity(authorizationUri: authorizationUri),
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> completeOAuthSignIn({
    required OAuthCallbackEntity callback,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OAuthTransactionModel?> transactionResult =
        await localDataSourceAbstraction.getOAuthTransaction();
    if (transactionResult.isLeft()) {
      return Left(
        transactionResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state read failure'),
        ),
      );
    }

    final OAuthTransactionModel? transaction = transactionResult.getOrElse(
      () => null,
    );
    if (transaction == null || transaction.state != callback.state) {
      await localDataSourceAbstraction.removeOAuthTransaction();
      return Left(
        SocialAuthFailure(
          message: 'The sign-in link could not be verified. Please try again.',
          rawError: StateError('OAuth callback state did not match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> exchangeResult =
        await remoteDataSourceAbstraction.exchangeOAuthCode(
          code: callback.code,
          codeVerifier: transaction.codeVerifier,
          cancelToken: cancelToken,
        );
    // Keep a valid exchanged session even if noncritical PKCE cleanup fails.
    await localDataSourceAbstraction.removeOAuthTransaction();
    if (exchangeResult.isLeft()) {
      return Left(
        exchangeResult.swap().getOrElse(
          () => throw StateError('Expected OAuth code exchange failure'),
        ),
      );
    }

    return Right(
      exchangeResult.getOrElse(
        () => throw StateError('Expected OAuth session data'),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> cancelOAuthSignIn() =>
      localDataSourceAbstraction.removeOAuthTransaction();

  @override
  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.requestPasswordRecovery(
    email: email.trim().toLowerCase(),
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.updatePassword(
    password: password,
    accessToken: accessToken,
    cancelToken: cancelToken,
  );
}
