import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/models/session_refresh_result_model.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/invalid_session_cleanup_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class SessionManagementRepositoryImplementation
    implements SessionManagementRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SessionManagementRepositoryImplementation({
    required this.localDataSourceAbstraction,
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> persistSession({
    required bool rememberMe,
    required String refreshToken,
    required String accessToken,
  }) async {
    final Either<Failure, String> rememberedTokenResult =
        await getRememberedRefreshTokenWithMigration();
    bool hasRememberedAccount = false;
    if (rememberedTokenResult.isLeft()) {
      final Failure failure = rememberedTokenResult.swap().getOrElse(
        () => throw StateError('Expected a remembered-account lookup failure'),
      );
      if (failure is! CacheKeyNotFoundFailure) return Left(failure);
    } else {
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> activeTokenResult =
        await localDataSourceAbstraction.saveActiveRefreshToken(
          refreshToken: refreshToken,
        );
    if (activeTokenResult.isLeft()) {
      return Left(
        activeTokenResult.swap().getOrElse(
          () => throw StateError('Expected an active-token storage failure'),
        ),
      );
    }

    if (!hasRememberedAccount && rememberMe) {
      final Either<Failure, Unit> rememberedSaveResult =
          await localDataSourceAbstraction.saveRememberedRefreshToken(
            refreshToken: refreshToken,
          );
      if (rememberedSaveResult.isLeft()) {
        return Left(
          rememberedSaveResult.swap().getOrElse(
            () =>
                throw StateError('Expected a remembered-token storage failure'),
          ),
        );
      }
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> rememberMeResult =
        await localDataSourceAbstraction.setWasRememberMe(
          wasRememberMe: hasRememberedAccount,
        );
    if (rememberMeResult.isLeft()) {
      return Left(
        rememberMeResult.swap().getOrElse(
          () => throw StateError('Expected a Remember Me preference failure'),
        ),
      );
    }

    final Either<Failure, Unit> sessionMarkerResult =
        await localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: true);
    if (sessionMarkerResult.isLeft()) {
      return Left(
        sessionMarkerResult.swap().getOrElse(
          () => throw StateError('Expected a session-marker storage failure'),
        ),
      );
    }

    AppConstants.accessToken = accessToken;
    AppConstants.refreshToken = refreshToken;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, SessionRefreshResultEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
    required RefreshTokenStorageLocation storageLocation,
  }) async {
    final Either<Failure, Response> responseResult =
        await remoteDataSourceAbstraction.refreshSession(
          data: <String, dynamic>{
            'grant_type': 'refresh_token',
            'refresh_token': refreshToken,
          },
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-session response failure'),
        ),
      );
    }

    final Response response = responseResult.getOrElse(
      () => throw StateError('Expected a refresh-session response'),
    );
    final SessionRefreshResultEntity refreshedSession;
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException(
          'The refresh-token service returned a non-object response',
        );
      }
      refreshedSession = SessionRefreshResultModel.fromJson(
        Map<String, dynamic>.from(responseData),
      ).toEntity();
    } on Failure catch (failure, stackTrace) {
      return Left(FailureMapper.fromObject(failure, stackTrace));
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'The refresh-token service returned invalid session data',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }

    final String nextRefreshToken =
        refreshedSession.refreshToken ?? refreshToken;
    if (refreshedSession.refreshToken != null) {
      final Either<Failure, Unit> saveTokenResult;
      if (storageLocation == RefreshTokenStorageLocation.rememberedAccount) {
        saveTokenResult = await localDataSourceAbstraction
            .saveRememberedRefreshToken(refreshToken: nextRefreshToken);
      } else {
        saveTokenResult = await localDataSourceAbstraction
            .saveActiveRefreshToken(refreshToken: nextRefreshToken);
      }
      if (saveTokenResult.isLeft()) {
        return Left(
          saveTokenResult.swap().getOrElse(
            () => throw StateError('Expected a rotated-token storage failure'),
          ),
        );
      }
    }

    AppConstants.accessToken = refreshedSession.accessToken;
    AppConstants.refreshToken = nextRefreshToken;
    return Right(
      SessionRefreshResultEntity(
        accessToken: refreshedSession.accessToken,
        userId: refreshedSession.userId,
        refreshToken: refreshedSession.refreshToken,
      ),
    );
  }

  @override
  Future<Either<Failure, SessionRefreshResultEntity>> refreshCurrentSession({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> refreshTokenResult =
        await localDataSourceAbstraction.getActiveRefreshToken();
    if (refreshTokenResult.isLeft()) {
      final Failure failure = refreshTokenResult.swap().getOrElse(
        () => throw StateError('Expected an active refresh-token failure'),
      );
      if (failure is CacheKeyNotFoundFailure) {
        return Left(
          SessionExpiredFailure(
            rawError: failure,
            stackTrace: failure.stackTrace,
          ),
        );
      }
      return Left(failure);
    }

    final String refreshToken = refreshTokenResult.getOrElse(
      () => throw StateError('Expected an active refresh token'),
    );
    if (refreshToken.trim().isEmpty) {
      return Left(
        SessionExpiredFailure(
          rawError: StateError('The active refresh token is empty'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    return refreshSession(
      refreshToken: refreshToken,
      cancelToken: cancelToken,
      storageLocation: RefreshTokenStorageLocation.activeSession,
    );
  }

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return getRememberedRefreshTokenWithMigration();
  }

  Future<Either<Failure, String>>
  getRememberedRefreshTokenWithMigration() async {
    final Either<Failure, String> rememberedTokenResult =
        await localDataSourceAbstraction.getRememberedRefreshToken();
    if (rememberedTokenResult.isRight()) return rememberedTokenResult;

    final Failure rememberedTokenFailure = rememberedTokenResult
        .swap()
        .getOrElse(
          () =>
              throw StateError('Expected a remembered-account lookup failure'),
        );
    if (rememberedTokenFailure is! CacheKeyNotFoundFailure) {
      return Left(rememberedTokenFailure);
    }

    final Either<Failure, bool> wasRememberMeResult = readBooleanPreference(
      result: localDataSourceAbstraction.getWasRememberMe(),
      key: 'wasRememberMe',
    );
    if (wasRememberMeResult.isLeft()) {
      return Left(
        wasRememberMeResult.swap().getOrElse(
          () => throw StateError('Expected a Remember Me status failure'),
        ),
      );
    }
    if (!wasRememberMeResult.getOrElse(() => false)) {
      return Left(rememberedTokenFailure);
    }

    final Either<Failure, String> legacyTokenResult =
        await localDataSourceAbstraction.getActiveRefreshToken();
    if (legacyTokenResult.isLeft()) return legacyTokenResult;
    final String legacyRefreshToken = legacyTokenResult.getOrElse(
      () => throw StateError('Expected the legacy remembered token'),
    );
    final Either<Failure, Unit> migrationResult =
        await localDataSourceAbstraction.saveRememberedRefreshToken(
          refreshToken: legacyRefreshToken,
        );
    if (migrationResult.isLeft()) {
      return Left(
        migrationResult.swap().getOrElse(
          () =>
              throw StateError('Expected a remembered-token migration failure'),
        ),
      );
    }
    return Right(legacyRefreshToken);
  }

  @override
  Future<Either<Failure, SessionStatusEntity>> getSessionStatus() async {
    final Either<Failure, bool> loggedInResult = readBooleanPreference(
      result: localDataSourceAbstraction.getSessionLoggedIn(),
      key: 'isLoggedIn',
    );
    if (loggedInResult.isLeft()) {
      return Left(
        loggedInResult.swap().getOrElse(
          () => throw StateError('Expected a logged-in status failure'),
        ),
      );
    }

    return Right(
      SessionStatusEntity(isLoggedIn: loggedInResult.getOrElse(() => false)),
    );
  }

  @override
  Future<Either<Failure, bool>> getWasRememberMe() async {
    return readBooleanPreference(
      result: localDataSourceAbstraction.getWasRememberMe(),
      key: 'wasRememberMe',
    );
  }

  Either<Failure, bool> readBooleanPreference({
    required Either<Failure, dynamic> result,
    required String key,
  }) {
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a cached session value failure'),
      );
      if (failure is CacheKeyNotFoundFailure) return const Right(false);
      return Left(failure);
    }

    final dynamic value = result.getOrElse(() => false);
    if (value is! bool) {
      final FormatException error = FormatException(
        'Cached value for $key is not a boolean',
      );
      return Left(
        CacheCorruptedFailure(
          message: 'A saved session preference has an invalid value',
          rawError: error,
          stackTrace: StackTrace.current,
        ),
      );
    }

    return Right(value);
  }

  @override
  Future<Either<Failure, Unit>> activateSavedAccount() async {
    final Either<Failure, String> rememberedTokenResult =
        await getRememberedRefreshTokenWithMigration();
    if (rememberedTokenResult.isLeft()) {
      return Left(
        rememberedTokenResult.swap().getOrElse(
          () => throw StateError('Expected a remembered-account token failure'),
        ),
      );
    }

    final String rememberedRefreshToken = rememberedTokenResult.getOrElse(
      () => throw StateError('Expected a remembered-account token'),
    );
    final Either<Failure, Unit> activeTokenResult =
        await localDataSourceAbstraction.saveActiveRefreshToken(
          refreshToken: rememberedRefreshToken,
        );
    if (activeTokenResult.isLeft()) {
      return Left(
        activeTokenResult.swap().getOrElse(
          () => throw StateError('Expected an active-token storage failure'),
        ),
      );
    }

    return localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: true);
  }

  @override
  Future<RemoveSavedAccountResultEntity> removeSavedAccount() async {
    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction
        .setSessionLoggedIn(isLoggedIn: false);
    if (sessionResult.isLeft()) {
      return RemoveSavedAccountResultEntity(
        savedAccountRemoved: false,
        sessionCleanupFailure: sessionResult.swap().getOrElse(
          () => throw StateError('Expected a session-marker cleanup failure'),
        ),
      );
    }

    final Either<Failure, Unit> rememberedTokenResult =
        await localDataSourceAbstraction.removeRememberedRefreshToken();
    if (rememberedTokenResult.isLeft()) {
      return RemoveSavedAccountResultEntity(
        savedAccountRemoved: false,
        savedAccountRemovalFailure: rememberedTokenResult.swap().getOrElse(
          () => throw StateError('Expected a saved-token removal failure'),
        ),
      );
    }

    Failure? sessionCleanupFailure;
    final Either<Failure, Unit> activeTokenResult =
        await localDataSourceAbstraction.removeActiveRefreshToken();
    if (activeTokenResult.isLeft()) {
      sessionCleanupFailure = activeTokenResult.swap().getOrElse(
        () => throw StateError('Expected an active-token cleanup failure'),
      );
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    final Either<Failure, Unit> rememberMeResult =
        await localDataSourceAbstraction.setWasRememberMe(wasRememberMe: false);
    if (rememberMeResult.isLeft() && sessionCleanupFailure == null) {
      sessionCleanupFailure = rememberMeResult.swap().getOrElse(
        () => throw StateError('Expected a Remember Me cleanup failure'),
      );
    }

    return RemoveSavedAccountResultEntity(
      savedAccountRemoved: true,
      sessionCleanupFailure: sessionCleanupFailure,
    );
  }

  @override
  Future<InvalidSessionCleanupResultEntity> clearInvalidSession() async {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    bool hasRememberedAccount = false;
    Failure? cleanupFailure;
    final Either<Failure, String> rememberedTokenResult =
        await getRememberedRefreshTokenWithMigration();
    if (rememberedTokenResult.isLeft()) {
      final Failure failure = rememberedTokenResult.swap().getOrElse(
        () => throw StateError('Expected a remembered-account lookup failure'),
      );
      if (failure is! CacheKeyNotFoundFailure) cleanupFailure = failure;
    } else {
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> activeTokenResult =
        await localDataSourceAbstraction.removeActiveRefreshToken();
    if (activeTokenResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = activeTokenResult.swap().getOrElse(
        () => throw StateError('Expected an active-token cleanup failure'),
      );
    }

    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction
        .setSessionLoggedIn(isLoggedIn: false);
    if (sessionResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected a session-marker cleanup failure'),
      );
    }

    if (sessionResult.isRight() && cleanupFailure == null) {
      final Either<Failure, Unit> rememberMeResult =
          await localDataSourceAbstraction.setWasRememberMe(
            wasRememberMe: hasRememberedAccount,
          );
      if (rememberMeResult.isLeft()) {
        cleanupFailure = rememberMeResult.swap().getOrElse(
          () =>
              throw StateError('Expected a Remember Me marker cleanup failure'),
        );
      }
    }

    return InvalidSessionCleanupResultEntity(
      shouldGoToLogin: sessionResult.isRight() && !hasRememberedAccount,
      cleanupFailure: cleanupFailure,
    );
  }

  @override
  Future<Either<Failure, SessionLogoutResultEntity>> logout() async {
    final Either<Failure, String> rememberedTokenResult =
        await getRememberedRefreshTokenWithMigration();
    bool hasRememberedAccount = false;
    if (rememberedTokenResult.isLeft()) {
      final Failure failure = rememberedTokenResult.swap().getOrElse(
        () => throw StateError('Expected a remembered-account lookup failure'),
      );
      if (failure is! CacheKeyNotFoundFailure) return Left(failure);
    } else {
      hasRememberedAccount = true;
    }

    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction
        .setSessionLoggedIn(isLoggedIn: false);
    if (sessionResult.isLeft()) {
      return Left(
        sessionResult.swap().getOrElse(
          () => throw StateError('Expected a logout session-marker failure'),
        ),
      );
    }

    Failure? sessionCleanupFailure;
    final Either<Failure, Unit> activeTokenResult =
        await localDataSourceAbstraction.removeActiveRefreshToken();
    if (activeTokenResult.isLeft()) {
      sessionCleanupFailure = activeTokenResult.swap().getOrElse(
        () => throw StateError(
          'Expected an active refresh-token cleanup failure',
        ),
      );
    }

    final Either<Failure, Unit> rememberMeResult =
        await localDataSourceAbstraction.setWasRememberMe(
          wasRememberMe: hasRememberedAccount,
        );
    if (rememberMeResult.isLeft() && sessionCleanupFailure == null) {
      sessionCleanupFailure = rememberMeResult.swap().getOrElse(
        () => throw StateError('Expected a remembered-account marker failure'),
      );
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    return Right(
      SessionLogoutResultEntity(
        wasRememberMe: hasRememberedAccount,
        sessionCleanupFailure: sessionCleanupFailure,
      ),
    );
  }

  @override
  Future<Either<Failure, String>> refreshAccessTokenForNetworkRetry({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SessionRefreshResultEntity> result =
        await refreshCurrentSession(cancelToken: cancelToken);
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a network session-refresh failure'),
        ),
      );
    }

    final SessionRefreshResultEntity refreshedSession = result.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );
    return Right(refreshedSession.accessToken);
  }
}
