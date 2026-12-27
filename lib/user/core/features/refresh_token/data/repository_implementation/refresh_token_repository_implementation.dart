import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_model.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/session_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/local/refresh_token_local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/remote/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failures.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/cache/shared_cache_methods.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/shared_secure_storage_methods.dart';

class RefreshTokenRepositoryImplementation implements RefreshTokenRepositoryAbstraction {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;
  final RefreshTokenLocalDataSourceAbstraction refreshTokenLocalDataSourceAbstraction;
  final RefreshTokenRemoteDataSourceAbstraction refreshTokenRemoteDataSourceAbstraction;

  const RefreshTokenRepositoryImplementation({required this.cacheHelper, required this.secureStorageHelper, required this.refreshTokenLocalDataSourceAbstraction, required this.refreshTokenRemoteDataSourceAbstraction});

  Future<Failure?> clearRememberedAccount() async {
    Failure? cleanupFailure;

    final Either<Failure, Unit> rememberedRefreshTokenRemovalResult = await secureStorageHelper.removeRememberedRefreshToken();
    if (rememberedRefreshTokenRemovalResult.isLeft()) {
      cleanupFailure = rememberedRefreshTokenRemovalResult.swap().getOrElse(() => throw StateError('Expected a remembered-token cleanup failure'));
    }

    final Either<Failure, Unit> activeSessionCleanupResult = await secureStorageHelper.clearActiveSession(cacheHelper: cacheHelper);
    if (cleanupFailure == null && activeSessionCleanupResult.isLeft()) {
      cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an active-session cleanup failure'));
    }

    if (cleanupFailure != null) {
      return cleanupFailure;
    }

    final Either<Failure, String> rememberedRefreshTokenVerificationResult = await secureStorageHelper.getRememberedRefreshToken();
    if (rememberedRefreshTokenVerificationResult.isRight()) {
      return CacheWriteFailure(message: 'The saved account refresh token could not be cleared from this device.', rawError: StateError('The remembered refresh token is still available after deletion'), stackTrace: StackTrace.current);
    }

    final Failure rememberedRefreshTokenVerificationFailure = rememberedRefreshTokenVerificationResult.swap().getOrElse(() => throw StateError('Expected a remembered-token verification failure'));
    if (rememberedRefreshTokenVerificationFailure is! CacheKeyNotFoundFailure) {
      return rememberedRefreshTokenVerificationFailure;
    }

    final Either<Failure, Unit> rememberMePreferenceSaveResult = await cacheHelper.saveRememberMePreference(value: false);
    if (rememberMePreferenceSaveResult.isLeft()) {
      return rememberMePreferenceSaveResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference cleanup failure'));
    }

    final Either<Failure, bool> rememberMePreferenceVerificationResult = cacheHelper.getRememberMePreference();
    if (rememberMePreferenceVerificationResult.isLeft()) {
      return rememberMePreferenceVerificationResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference verification failure'));
    }

    final bool isRememberMeStillEnabled = rememberMePreferenceVerificationResult.getOrElse(() => throw StateError('Expected the Remember Me preference'));
    if (isRememberMeStillEnabled) {
      return CacheWriteFailure(message: 'The saved account preference could not be cleared from this device.', rawError: StateError('Remember Me is still enabled after cleanup'), stackTrace: StackTrace.current);
    }

    return null;
  }

  @override
  Future<Either<Failure, SessionEntity>> refreshCurrentSession({required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Session refresh was cancelled before it started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, String> activeRefreshTokenResult = await secureStorageHelper.getActiveRefreshToken();
    if (activeRefreshTokenResult.isLeft()) {
      return Left(activeRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token read failure')));
    }

    final String activeRefreshToken = activeRefreshTokenResult.getOrElse(() => throw StateError('Expected a stored active refresh token'));
    if (activeRefreshToken.trim().isEmpty) {
      final FormatException error = FormatException('The stored refresh token is empty');
      return Left(CacheCorruptedFailure(message: 'The current session refresh token is empty or invalid.', rawError: error, stackTrace: StackTrace.current));
    }

    bool activeSessionIsRemembered = false;
    final Either<Failure, String> rememberedRefreshTokenResult = await secureStorageHelper.getRememberedRefreshToken();

    if (rememberedRefreshTokenResult.isLeft()) {
      final Failure failure = rememberedRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-refresh-token read failure'));
      if (failure is! CacheKeyNotFoundFailure) {
        return Left(failure);
      }
    } else {
      final String rememberedRefreshToken = rememberedRefreshTokenResult.getOrElse(() => throw StateError('Expected a saved refresh token'));
      activeSessionIsRemembered = activeRefreshToken.trim() == rememberedRefreshToken.trim();
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Session refresh was cancelled before the server request', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> refreshResult = await refreshTokenRemoteDataSourceAbstraction.refreshSession(refreshToken: activeRefreshToken.trim(), cancelToken: cancelToken);

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(() => throw StateError('Expected a current-session refresh failure'));

      if (failure is RefreshTokenInvalidFailure ||
          failure is AccountAccessTerminatedFailure) {
        Failure? cleanupFailure;

        if (activeSessionIsRemembered) {
          cleanupFailure = await clearRememberedAccount();
        } else {
          final Either<Failure, Unit> activeSessionCleanupResult = await secureStorageHelper.clearActiveSession(cacheHelper: cacheHelper);
          if (activeSessionCleanupResult.isLeft()) {
            cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an invalid-session cleanup failure'));
          }
        }

        if (cleanupFailure != null) {
          return Left(CacheWriteFailure(message: 'The current session expired, and its local session data could not be fully cleared.', rawError: <String, Object?>{'refreshFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
        }

        if (activeSessionIsRemembered) {
          if (failure is AccountAccessTerminatedFailure) {
            return Left(failure);
          }
          return Left(RememberedAccountSessionRemovedFailure(code: failure.code, rawError: failure, stackTrace: failure.stackTrace ?? StackTrace.current));
        }
      }

      return Left(failure);
    }

    final Response response = refreshResult.getOrElse(() => throw StateError('Expected a current-session refresh response'));
    late final SessionModel sessionModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication session-refresh response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      final InvalidResponseFailure failure = InvalidResponseFailure(message: 'Authentication returned an invalid refreshed session', rawError: error, stackTrace: stackTrace);
      Failure? cleanupFailure;

      if (activeSessionIsRemembered) {
        cleanupFailure = await clearRememberedAccount();
      } else {
        final Either<Failure, Unit> activeSessionCleanupResult = await secureStorageHelper.clearActiveSession(cacheHelper: cacheHelper);
        if (activeSessionCleanupResult.isLeft()) {
          cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a malformed-session cleanup failure'));
        }
      }

      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The server refreshed the session, but its response was invalid and local session data could not be fully cleared.', rawError: <String, Object?>{'sessionFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(failure);
    }

    final SessionEntity session = sessionModel.toEntity();
    Failure? persistenceFailure;

    if (activeSessionIsRemembered) {
      final Either<Failure, Unit> rememberedRefreshTokenSaveResult = await secureStorageHelper.saveRememberedRefreshToken(refreshToken: session.refreshToken);
      if (rememberedRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = rememberedRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a rotated remembered-token storage failure'));
        final Failure? cleanupFailure = await clearRememberedAccount();

        if (cleanupFailure != null) {
          return Left(CacheWriteFailure(message: 'The session token was rotated, but it could not be saved and the stale local session data could not be fully cleared.', rawError: <String, Object?>{'tokenStorageFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
        }

        return Left(persistenceFailure);
      }
    }

    final Either<Failure, Unit> accessTokenSaveResult = await secureStorageHelper.saveAccessTokenPreference(accessToken: session.accessToken);
    if (accessTokenSaveResult.isLeft()) {
      persistenceFailure = accessTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a refreshed access-token storage failure'));
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> activeRefreshTokenSaveResult = await secureStorageHelper.saveActiveRefreshToken(refreshToken: session.refreshToken);
      if (activeRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = activeRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a rotated refresh-token storage failure'));
      }
    }

    if (persistenceFailure != null) {
      final Either<Failure, Unit> activeSessionCleanupResult = await secureStorageHelper.clearActiveSession(cacheHelper: cacheHelper);
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a refreshed-session cleanup failure'));
        return Left(CacheWriteFailure(message: 'The server refreshed the session, but the new tokens could not be fully stored or cleared.', rawError: <String, Object?>{'sessionStorageFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
      }

      return Left(persistenceFailure);
    }

    return Right(session);
  }

  @override
  Future<Either<Failure, SessionEntity>> refreshRememberedSession({required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Remembered-session refresh was cancelled before it started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, String> rememberedRefreshTokenResult = await refreshTokenLocalDataSourceAbstraction.getRememberedRefreshToken();
    if (rememberedRefreshTokenResult.isLeft()) {
      final Failure failure = rememberedRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-token read failure'));
      if (failure is! CacheKeyNotFoundFailure) return Left(failure);

      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account has no refresh token, and its local account data could not be fully cleared.', rawError: <String, Object?>{'missingTokenFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }
      return Left(RememberedAccountSessionRemovedFailure(code: failure.code, rawError: failure, stackTrace: failure.stackTrace ?? StackTrace.current));
    }

    final String rememberedRefreshToken = rememberedRefreshTokenResult.getOrElse(() => throw StateError('Expected a saved refresh token'));
    if (rememberedRefreshToken.trim().isEmpty) {
      final CacheCorruptedFailure failure = CacheCorruptedFailure(message: 'The saved account refresh token is empty or invalid.', rawError: FormatException('The remembered refresh token is empty'), stackTrace: StackTrace.current);
      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account refresh token is invalid, and its local account data could not be fully cleared.', rawError: <String, Object?>{'tokenFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }
      return Left(RememberedAccountSessionRemovedFailure(rawError: failure, stackTrace: failure.stackTrace ?? StackTrace.current));
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Remembered-session refresh was cancelled before the server request', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> refreshResult = await refreshTokenRemoteDataSourceAbstraction.refreshSession(refreshToken: rememberedRefreshToken.trim(), cancelToken: cancelToken);
    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(() => throw StateError('Expected a remembered-session refresh failure'));
      if (failure is! RefreshTokenInvalidFailure &&
          failure is! AccountAccessTerminatedFailure) {
        return Left(failure);
      }

      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account session expired, and its local account data could not be fully cleared.', rawError: <String, Object?>{'refreshFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }
      if (failure is AccountAccessTerminatedFailure) return Left(failure);
      return Left(RememberedAccountSessionRemovedFailure(code: failure.code, rawError: failure, stackTrace: failure.stackTrace ?? StackTrace.current));
    }

    final Response response = refreshResult.getOrElse(() => throw StateError('Expected a remembered-session response'));
    late final SessionModel sessionModel;
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Remembered-session refresh response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      final InvalidResponseFailure failure = InvalidResponseFailure(message: 'Authentication returned an invalid refreshed saved-account session', rawError: error, stackTrace: stackTrace);
      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account token was rotated, but the response was invalid and its local account data could not be fully cleared.', rawError: <String, Object?>{'sessionFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }
      return Left(failure);
    }

    final SessionEntity session = sessionModel.toEntity();
    final Either<Failure, Unit> rememberedRefreshTokenSaveResult = await refreshTokenLocalDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: session.refreshToken);
    if (rememberedRefreshTokenSaveResult.isLeft()) {
      final Failure failure = rememberedRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a rotated remembered-token storage failure'));
      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account token was rotated, but its new value could not be saved and cleanup failed.', rawError: <String, Object?>{'tokenStorageFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }
      return Left(failure);
    }

    return Right(session);
  }
}
