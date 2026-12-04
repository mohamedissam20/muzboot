import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/models/oauth_transaction_model.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  static const String codeVerifierKey = 'supabase_oauth_code_verifier_v1';
  static const String oauthStateKey = 'supabase_oauth_state_v1';
  static const String rememberedEmailKey = 'supabase_remembered_email_v1';

  final SecureStorageHelper secureStorageHelper;
  final CacheHelper cacheHelper;

  LocalDataSourceImplementation({
    required this.secureStorageHelper,
    required this.cacheHelper,
  });

  @override
  Future<Either<Failure, Unit>> saveOAuthTransaction({
    required OAuthTransactionModel transaction,
  }) async {
    final Either<Failure, Unit> verifierResult = await secureStorageHelper
        .saveData(key: codeVerifierKey, value: transaction.codeVerifier);
    if (verifierResult.isLeft()) {
      return Left(
        verifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier storage failure'),
        ),
      );
    }

    final Either<Failure, Unit> stateResult = await secureStorageHelper
        .saveData(key: oauthStateKey, value: transaction.state);
    if (stateResult.isLeft()) {
      await secureStorageHelper.removeData(key: codeVerifierKey);
      return Left(
        stateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state storage failure'),
        ),
      );
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, OAuthTransactionModel?>> getOAuthTransaction() async {
    final Either<Failure, bool> hasVerifierResult = await secureStorageHelper
        .containsKey(key: codeVerifierKey);
    if (hasVerifierResult.isLeft()) {
      return Left(
        hasVerifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier lookup failure'),
        ),
      );
    }
    final bool hasVerifier = hasVerifierResult.getOrElse(
      () => throw StateError('Expected OAuth verifier lookup result'),
    );

    final Either<Failure, bool> hasStateResult = await secureStorageHelper
        .containsKey(key: oauthStateKey);
    if (hasStateResult.isLeft()) {
      return Left(
        hasStateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state lookup failure'),
        ),
      );
    }
    final bool hasState = hasStateResult.getOrElse(
      () => throw StateError('Expected OAuth state lookup result'),
    );
    if (!hasVerifier && !hasState) return const Right(null);
    if (!hasVerifier || !hasState) {
      await removeOAuthTransaction();
      return Left(
        InvalidResponseFailure(
          message: 'The sign-in attempt expired. Please try again.',
          rawError: StateError(
            'Incomplete OAuth transaction in secure storage',
          ),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, String> verifierResult = await secureStorageHelper
        .getData(key: codeVerifierKey);
    if (verifierResult.isLeft()) {
      return Left(
        verifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier read failure'),
        ),
      );
    }
    final Either<Failure, String> stateResult = await secureStorageHelper
        .getData(key: oauthStateKey);
    if (stateResult.isLeft()) {
      return Left(
        stateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state read failure'),
        ),
      );
    }

    return Right(
      OAuthTransactionModel(
        codeVerifier: verifierResult.getOrElse(
          () => throw StateError('Expected OAuth code verifier'),
        ),
        state: stateResult.getOrElse(
          () => throw StateError('Expected OAuth state'),
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> removeOAuthTransaction() async {
    final Either<Failure, Unit> verifierResult = await secureStorageHelper
        .removeData(key: codeVerifierKey);
    if (verifierResult.isLeft()) {
      return Left(
        verifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier cleanup failure'),
        ),
      );
    }
    final Either<Failure, Unit> stateResult = await secureStorageHelper
        .removeData(key: oauthStateKey);
    if (stateResult.isLeft()) {
      return Left(
        stateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state cleanup failure'),
        ),
      );
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, String?>> getRememberedEmail() async {
    final Either<Failure, dynamic> result = cacheHelper.getData(
      key: rememberedEmailKey,
    );
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected remembered-email read failure'),
      );
      if (failure is CacheKeyNotFoundFailure) return const Right(null);
      return Left(failure);
    }

    final dynamic value = result.getOrElse(() => null);
    if (value is! String) {
      return Left(
        InvalidResponseFailure(
          message: 'The saved email is not valid.',
          rawError: FormatException('Saved email must be a string'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final String email = value.trim().toLowerCase();
    return Right(email.isEmpty ? null : email);
  }

  @override
  Future<Either<Failure, Unit>> setRememberedEmail({
    required String? email,
  }) async {
    final String? normalizedEmail = email?.trim().toLowerCase();
    if (normalizedEmail == null || normalizedEmail.isEmpty) {
      return cacheHelper.removeData(key: rememberedEmailKey);
    }
    return cacheHelper.saveData(
      key: rememberedEmailKey,
      value: normalizedEmail,
    );
  }
}
