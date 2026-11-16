import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/invalid_session_cleanup_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class SessionManagementRepositoryImplementation implements SessionManagementRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  SessionManagementRepositoryImplementation({required this.localDataSourceAbstraction});

  @override
  Future<Either<Failure, String>> getActiveRefreshToken() {
    return localDataSourceAbstraction.getActiveRefreshToken();
  }

  @override
  Future<Either<Failure, Unit>> persistRefreshedSession({required String currentRefreshToken, required String accessToken, required String? rotatedRefreshToken, required bool updateRememberedAccountToken}) async {
    final String nextRefreshToken = rotatedRefreshToken ?? currentRefreshToken;
    if (rotatedRefreshToken != null) {
      final Either<Failure, Unit> saveTokenResult;
      if (updateRememberedAccountToken) {
        saveTokenResult = await localDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: nextRefreshToken);
      } else {
        saveTokenResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: nextRefreshToken);
      }
      if (saveTokenResult.isLeft()) {
        return Left(saveTokenResult.swap().getOrElse(() => throw StateError('Expected a rotated-token storage failure')));
      }
    }

    AppConstants.accessToken = accessToken;
    AppConstants.refreshToken = nextRefreshToken;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> persistSession({required bool rememberMe, required String refreshToken, required String accessToken}) async {
    final Either<Failure, String> rememberedTokenResult = await getRememberedRefreshTokenWithMigration();
    bool hasRememberedAccount = false;
    if (rememberedTokenResult.isLeft()) {
      final Failure failure = rememberedTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-account lookup failure'));
      if (failure is! CacheKeyNotFoundFailure) return Left(failure);
    } else {
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> activeTokenResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: refreshToken);
    if (activeTokenResult.isLeft()) {
      return Left(activeTokenResult.swap().getOrElse(() => throw StateError('Expected an active-token storage failure')));
    }

    if (!hasRememberedAccount && rememberMe) {
      final Either<Failure, Unit> rememberedSaveResult = await localDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: refreshToken);
      if (rememberedSaveResult.isLeft()) {
        return Left(rememberedSaveResult.swap().getOrElse(() => throw StateError('Expected a remembered-token storage failure')));
      }
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> rememberMeResult = await localDataSourceAbstraction.saveRememberMePreference(value: hasRememberedAccount);
    if (rememberMeResult.isLeft()) {
      return Left(rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference failure')));
    }

    final Either<Failure, Unit> sessionMarkerResult = await localDataSourceAbstraction.saveLoggedInPreference(value: true);
    if (sessionMarkerResult.isLeft()) {
      return Left(sessionMarkerResult.swap().getOrElse(() => throw StateError('Expected a session-marker storage failure')));
    }

    AppConstants.accessToken = accessToken;
    AppConstants.refreshToken = refreshToken;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, String>> getRememberedRefreshTokenWithMigration() async {
    final Either<Failure, String> rememberedTokenResult = await localDataSourceAbstraction.getRememberedRefreshToken();
    if (rememberedTokenResult.isRight()) return rememberedTokenResult;

    final Failure rememberedTokenFailure = rememberedTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-account lookup failure'));
    if (rememberedTokenFailure is! CacheKeyNotFoundFailure) {
      return Left(rememberedTokenFailure);
    }

    final Either<Failure, bool> wasRememberMeResult = readBooleanPreference(
      result: localDataSourceAbstraction.getRememberMePreference(),
      key: 'wasRememberMe',
    );
    if (wasRememberMeResult.isLeft()) {
      return Left(wasRememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me status failure')));
    }
    if (!wasRememberMeResult.getOrElse(() => false)) {
      return Left(rememberedTokenFailure);
    }

    final Either<Failure, String> legacyTokenResult = await localDataSourceAbstraction.getActiveRefreshToken();
    if (legacyTokenResult.isLeft()) return legacyTokenResult;
    final String legacyRefreshToken = legacyTokenResult.getOrElse(() => throw StateError('Expected the legacy remembered token'));
    final Either<Failure, Unit> migrationResult = await localDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: legacyRefreshToken);
    if (migrationResult.isLeft()) {
      return Left(migrationResult.swap().getOrElse(() => throw StateError('Expected a remembered-token migration failure')));
    }
    return Right(legacyRefreshToken);
  }

  @override
  Future<Either<Failure, SessionStatusEntity>> getSessionStatus() async {
    final Either<Failure, bool> loggedInResult = readBooleanPreference(
      result: localDataSourceAbstraction.getLoggedInPreference(),
      key: 'isLoggedIn',
    );
    if (loggedInResult.isLeft()) {
      return Left(loggedInResult.swap().getOrElse(() => throw StateError('Expected a logged-in status failure')));
    }

    final Either<Failure, bool> rememberedAccountResult = readBooleanPreference(
      result: localDataSourceAbstraction.getRememberMePreference(),
      key: 'wasRememberMe',
    );
    if (rememberedAccountResult.isLeft()) {
      return Left(rememberedAccountResult.swap().getOrElse(() => throw StateError('Expected a Remember Me status failure')));
    }

    return Right(SessionStatusEntity(isLoggedIn: loggedInResult.getOrElse(() => false), hasRememberedAccount: rememberedAccountResult.getOrElse(() => false)));
  }

  Either<Failure, bool> readBooleanPreference({required Either<Failure, dynamic> result, required String key}) {
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a cached session value failure'));
      if (failure is CacheKeyNotFoundFailure) return const Right(false);
      return Left(failure);
    }

    final dynamic value = result.getOrElse(() => false);
    if (value is! bool) {
      final FormatException error = FormatException('Cached value for $key is not a boolean');
      return Left(CacheCorruptedFailure(message: 'A saved session preference has an invalid value', rawError: error, stackTrace: StackTrace.current));
    }

    return Right(value);
  }

  @override
  Future<Either<Failure, Unit>> activateSavedAccount() async {
    final Either<Failure, String> rememberedTokenResult = await getRememberedRefreshTokenWithMigration();
    if (rememberedTokenResult.isLeft()) {
      return Left(rememberedTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-account token failure')));
    }

    final String rememberedRefreshToken = rememberedTokenResult.getOrElse(() => throw StateError('Expected a remembered-account token'));
    final Either<Failure, Unit> activeTokenResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: rememberedRefreshToken);
    if (activeTokenResult.isLeft()) {
      return Left(activeTokenResult.swap().getOrElse(() => throw StateError('Expected an active-token storage failure')));
    }

    return localDataSourceAbstraction.saveLoggedInPreference(value: true);
  }

  @override
  Future<RemoveSavedAccountResultEntity> removeSavedAccount() async {
    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction.saveLoggedInPreference(value: false);
    if (sessionResult.isLeft()) {
      return RemoveSavedAccountResultEntity(savedAccountRemoved: false, sessionCleanupFailure: sessionResult.swap().getOrElse(() => throw StateError('Expected a session-marker cleanup failure')));
    }

    final Either<Failure, Unit> rememberedTokenResult = await localDataSourceAbstraction.removeRememberedRefreshToken();
    if (rememberedTokenResult.isLeft()) {
      return RemoveSavedAccountResultEntity(savedAccountRemoved: false, savedAccountRemovalFailure: rememberedTokenResult.swap().getOrElse(() => throw StateError('Expected a saved-token removal failure')));
    }

    Failure? sessionCleanupFailure;
    final Either<Failure, Unit> activeTokenResult = await localDataSourceAbstraction.removeActiveRefreshToken();
    if (activeTokenResult.isLeft()) {
      sessionCleanupFailure = activeTokenResult.swap().getOrElse(() => throw StateError('Expected an active-token cleanup failure'));
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    final Either<Failure, Unit> rememberMeResult = await localDataSourceAbstraction.saveRememberMePreference(value: false);
    if (rememberMeResult.isLeft() && sessionCleanupFailure == null) {
      sessionCleanupFailure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me cleanup failure'));
    }

    return RemoveSavedAccountResultEntity(savedAccountRemoved: true, sessionCleanupFailure: sessionCleanupFailure);
  }

  @override
  Future<InvalidSessionCleanupResultEntity> clearInvalidSession() async {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    bool hasRememberedAccount = false;
    Failure? cleanupFailure;
    final Either<Failure, String> rememberedTokenResult = await getRememberedRefreshTokenWithMigration();
    if (rememberedTokenResult.isLeft()) {
      final Failure failure = rememberedTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-account lookup failure'));
      if (failure is! CacheKeyNotFoundFailure) cleanupFailure = failure;
    } else {
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> activeTokenResult = await localDataSourceAbstraction.removeActiveRefreshToken();
    if (activeTokenResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = activeTokenResult.swap().getOrElse(() => throw StateError('Expected an active-token cleanup failure'));
    }

    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction.saveLoggedInPreference(value: false);
    if (sessionResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = sessionResult.swap().getOrElse(() => throw StateError('Expected a session-marker cleanup failure'));
    }

    if (sessionResult.isRight() && cleanupFailure == null) {
      final Either<Failure, Unit> rememberMeResult = await localDataSourceAbstraction.saveRememberMePreference(value: hasRememberedAccount);
      if (rememberMeResult.isLeft()) {
        cleanupFailure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me marker cleanup failure'));
      }
    }

    return InvalidSessionCleanupResultEntity(shouldGoToLogin: sessionResult.isRight() && !hasRememberedAccount, cleanupFailure: cleanupFailure);
  }

  @override
  Future<Either<Failure, SessionLogoutResultEntity>> logout() async {
    final Either<Failure, String> rememberedTokenResult = await getRememberedRefreshTokenWithMigration();
    bool hasRememberedAccount = false;
    if (rememberedTokenResult.isLeft()) {
      final Failure failure = rememberedTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-account lookup failure'));
      if (failure is! CacheKeyNotFoundFailure) return Left(failure);
    } else {
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction.saveLoggedInPreference(value: false);
    if (sessionResult.isLeft()) {
      return Left(sessionResult.swap().getOrElse(() => throw StateError('Expected a logout session-marker failure')));
    }

    Failure? sessionCleanupFailure;
    final Either<Failure, Unit> activeTokenResult = await localDataSourceAbstraction.removeActiveRefreshToken();
    if (activeTokenResult.isLeft()) {
      sessionCleanupFailure = activeTokenResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token cleanup failure'));
    }

    final Either<Failure, Unit> rememberMeResult = await localDataSourceAbstraction.saveRememberMePreference(value: hasRememberedAccount);
    if (rememberMeResult.isLeft() && sessionCleanupFailure == null) {
      sessionCleanupFailure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a remembered-account marker failure'));
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    return Right(SessionLogoutResultEntity(wasRememberMe: hasRememberedAccount, sessionCleanupFailure: sessionCleanupFailure));
  }
}
