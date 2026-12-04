import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/models/oauth_transaction_model.dart';
import 'package:shopping/user/features/authentication/account_access/data/repository_implementation/account_access_repository_implementation.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

import 'test_doubles.dart';

void main() {
  group('Account access repository', () {
    test(
      'phone signup falls back to login exactly once when number exists',
      () async {
        final FakeAccountRemoteDataSource remoteDataSource =
            FakeAccountRemoteDataSource()
              ..phoneResults = <Either<Failure, Unit>>[
                Left(
                  PhoneAlreadyInUseFailure(
                    rawError: StateError('already registered'),
                    stackTrace: StackTrace.current,
                  ),
                ),
                const Right(unit),
              ];
        final AccountAccessRepositoryImplementation repository =
            createAccountRepository(remoteDataSource);

        final Either<Failure, VerificationChallengeEntity> result =
            await repository.requestPhoneOtp(
              phone: '+15555550123',
              createUser: true,
              countryCode: '+1',
              countryKey: 'US',
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(remoteDataSource.phoneRequests, <bool>[true, false]);
        expect(
          result
              .getOrElse(() => throw StateError('Expected phone challenge'))
              .purpose,
          VerificationPurpose.phoneAccess,
        );
      },
    );

    test('unrelated phone failure does not retry with login mode', () async {
      final Failure networkFailure = UnknownFailure(
        message: 'simulated network failure',
        rawError: StateError('offline'),
        stackTrace: StackTrace.current,
      );
      final FakeAccountRemoteDataSource remoteDataSource =
          FakeAccountRemoteDataSource()
            ..phoneResults = <Either<Failure, Unit>>[Left(networkFailure)];
      final AccountAccessRepositoryImplementation repository =
          createAccountRepository(remoteDataSource);

      final Either<Failure, VerificationChallengeEntity> result =
          await repository.requestPhoneOtp(
            phone: '+15555550123',
            createUser: true,
            countryCode: '+1',
            countryKey: 'US',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => networkFailure),
        same(networkFailure),
      );
      expect(remoteDataSource.phoneRequests, <bool>[true]);
    });

    test(
      'email signup trims and lowercases before sending REST request',
      () async {
        final FakeAccountRemoteDataSource remoteDataSource =
            FakeAccountRemoteDataSource();
        final AccountAccessRepositoryImplementation repository =
            createAccountRepository(remoteDataSource);

        final Either<Failure, VerificationChallengeEntity> result =
            await repository.signUpWithEmail(
              email: '  TEST@EXAMPLE.INVALID ',
              password: 'a-synthetic-password',
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(remoteDataSource.signupEmail, 'test@example.invalid');
      },
    );

    test(
      'OAuth authorization stores PKCE state before returning the URI',
      () async {
        final FakeAccountLocalDataSource localDataSource =
            FakeAccountLocalDataSource();
        final FakeAccountRemoteDataSource remoteDataSource =
            FakeAccountRemoteDataSource();
        final AccountAccessRepositoryImplementation repository =
            createAccountRepository(remoteDataSource, localDataSource);

        final Either<Failure, OAuthAuthorizationRequestEntity> result =
            await repository.startOAuthSignIn(
              provider: OAuthProvider.google,
              redirectUri: 'com.example.shopping.auth://callback',
            );

        expect(result.isRight(), isTrue);
        expect(localDataSource.savedTransaction, isNotNull);
        expect(localDataSource.savedTransaction!.state, isNotEmpty);
        expect(
          remoteDataSource.oauthState,
          localDataSource.savedTransaction!.state,
        );
        expect(remoteDataSource.oauthCodeChallenge, isNotEmpty);
        expect(
          result
              .getOrElse(() => throw StateError('Expected OAuth URI'))
              .authorizationUri,
          Uri.parse('https://auth.example.invalid/authorize'),
        );
      },
    );

    test(
      'OAuth callback with wrong state is rejected and transaction removed',
      () async {
        final FakeAccountLocalDataSource localDataSource =
            FakeAccountLocalDataSource()
              ..oauthTransaction = const OAuthTransactionModel(
                codeVerifier: 'test-verifier',
                state: 'expected-state',
              );
        final FakeAccountRemoteDataSource remoteDataSource =
            FakeAccountRemoteDataSource();
        final AccountAccessRepositoryImplementation repository =
            createAccountRepository(remoteDataSource, localDataSource);

        final Either<Failure, SupabaseSessionEntity> result = await repository
            .completeOAuthSignIn(
              callback: const OAuthCallbackEntity(
                code: 'synthetic-code',
                state: 'wrong-state',
              ),
              cancelToken: CancelToken(),
            );

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected OAuth failure'),
          ),
          isA<SocialAuthFailure>(),
        );
        expect(remoteDataSource.oauthExchangeCalls, 0);
        expect(localDataSource.removeTransactionCalls, 1);
        expect(localDataSource.oauthTransaction, isNull);
      },
    );

    test('OAuth callback exchanges once with saved verifier then consumes transaction', () async {
      final FakeAccountLocalDataSource localDataSource =
          FakeAccountLocalDataSource()
            ..oauthTransaction = const OAuthTransactionModel(
              codeVerifier: 'test-verifier',
              state: 'expected-state',
            );
      final FakeAccountRemoteDataSource remoteDataSource =
          FakeAccountRemoteDataSource();
      final AccountAccessRepositoryImplementation repository =
          createAccountRepository(remoteDataSource, localDataSource);

      final Either<Failure, SupabaseSessionEntity> result = await repository
          .completeOAuthSignIn(
            callback: const OAuthCallbackEntity(
              code: 'synthetic-code',
              state: 'expected-state',
            ),
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(remoteDataSource.oauthExchangeCalls, 1);
      expect(remoteDataSource.exchangedVerifier, 'test-verifier');
      expect(localDataSource.oauthTransaction, isNull);
      expect(localDataSource.removeTransactionCalls, 1);
    });
  });
}

AccountAccessRepositoryImplementation createAccountRepository(
  FakeAccountRemoteDataSource remoteDataSource, [
  FakeAccountLocalDataSource? localDataSource,
]) => AccountAccessRepositoryImplementation(
  remoteDataSourceAbstraction: remoteDataSource,
  localDataSourceAbstraction: localDataSource ?? FakeAccountLocalDataSource(),
  configuration: const SupabaseRestConfiguration(
    projectUrl: 'https://project.example.invalid',
    publishableKey: 'synthetic-public-key',
  ),
);

class FakeAccountLocalDataSource implements LocalDataSourceAbstraction {
  OAuthTransactionModel? oauthTransaction;
  OAuthTransactionModel? savedTransaction;
  Either<Failure, Unit> saveTransactionResult = const Right(unit);
  Either<Failure, OAuthTransactionModel?> readTransactionResult = const Right(
    null,
  );
  Either<Failure, Unit> removeTransactionResult = const Right(unit);
  Either<Failure, String?> rememberedEmailResult = const Right(null);
  Either<Failure, Unit> rememberedEmailWriteResult = const Right(unit);
  String? rememberedEmail;
  int removeTransactionCalls = 0;

  @override
  Future<Either<Failure, String?>> getRememberedEmail() async =>
      rememberedEmailResult;

  @override
  Future<Either<Failure, Unit>> setRememberedEmail({
    required String? email,
  }) async {
    if (rememberedEmailWriteResult.isRight()) rememberedEmail = email;
    return rememberedEmailWriteResult;
  }

  @override
  Future<Either<Failure, OAuthTransactionModel?>> getOAuthTransaction() async =>
      readTransactionResult.isRight()
      ? Right(oauthTransaction)
      : readTransactionResult;

  @override
  Future<Either<Failure, Unit>> saveOAuthTransaction({
    required OAuthTransactionModel transaction,
  }) async {
    if (saveTransactionResult.isRight()) {
      oauthTransaction = transaction;
      savedTransaction = transaction;
    }
    return saveTransactionResult;
  }

  @override
  Future<Either<Failure, Unit>> removeOAuthTransaction() async {
    removeTransactionCalls++;
    if (removeTransactionResult.isRight()) oauthTransaction = null;
    return removeTransactionResult;
  }
}

class FakeAccountRemoteDataSource implements RemoteDataSourceAbstraction {
  List<Either<Failure, Unit>> phoneResults = <Either<Failure, Unit>>[
    const Right(unit),
  ];
  Either<Failure, Unit> signupResult = const Right(unit);
  Either<Failure, SupabaseSessionEntity> oauthExchangeResult = Right(
    testSession(providers: const ['google']),
  );
  String? signupEmail;
  String? oauthState;
  String? oauthCodeChallenge;
  String? exchangedVerifier;
  int phoneCalls = 0;
  int oauthExchangeCalls = 0;
  final List<bool> phoneRequests = <bool>[];

  @override
  Future<Either<Failure, Unit>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    signupEmail = email;
    return signupResult;
  }

  @override
  Future<Either<Failure, Unit>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) async {
    phoneRequests.add(createUser);
    final int currentCall = phoneCalls;
    phoneCalls++;
    return phoneResults[currentCall];
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async => Right(testSession());

  @override
  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  }) async => Right(testSession());

  @override
  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) async => const Right(unit);

  @override
  Uri createOAuthAuthorizationUri({
    required OAuthProvider provider,
    required String redirectUri,
    required String codeChallenge,
    required String state,
  }) {
    oauthState = state;
    oauthCodeChallenge = codeChallenge;
    return Uri.parse('https://auth.example.invalid/authorize');
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> exchangeOAuthCode({
    required String code,
    required String codeVerifier,
    required CancelToken cancelToken,
  }) async {
    oauthExchangeCalls++;
    exchangedVerifier = codeVerifier;
    return oauthExchangeResult;
  }

  @override
  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) async => const Right(unit);
}
