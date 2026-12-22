import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/logout/data/data_source/remote/logout_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/logout/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/core/features/logout/domain/repository_abstraction/logout_repository_abstraction.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/cache/shared_cache_methods.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/shared_secure_storage_methods.dart';

class LogoutRepositoryImplementation implements LogoutRepositoryAbstraction {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;
  final LogoutRemoteDataSourceAbstraction logoutRemoteDataSourceAbstraction;

  const LogoutRepositoryImplementation({
    required this.cacheHelper,
    required this.secureStorageHelper,
    required this.logoutRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, LogoutResultEntity>> logout({
    required CancelToken cancelToken,
    bool revokeRemoteSession = true,
  }) async {
    if (cancelToken.isCancelled) {
      return Left(
        CancelledRequestFailure(
          message: 'Logout was cancelled before it started',
          rawError: cancelToken,
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, bool> rememberMePreferenceResult = cacheHelper
        .getRememberMePreference();
    if (rememberMePreferenceResult.isLeft()) {
      final Failure rememberMeFailure = rememberMePreferenceResult
          .swap()
          .getOrElse(
            () => throw StateError('Expected a Remember Me preference failure'),
          );
      final Either<Failure, Unit> activeSessionCleanupResult =
          await secureStorageHelper.clearActiveSession(
            cacheHelper: cacheHelper,
          );
      if (activeSessionCleanupResult.isLeft()) {
        final Failure
        cleanupFailure = activeSessionCleanupResult.swap().getOrElse(
          () => throw StateError(
            'Expected active-session cleanup after a Remember Me read failure',
          ),
        );
        return Left(
          CacheWriteFailure(
            message: 'The saved-account state could not be read, and the active session could not be fully cleared.',
            rawError: <String, Object?>{
              'rememberMeReadFailure': rememberMeFailure,
              'sessionCleanupFailure': cleanupFailure,
            },
            stackTrace: rememberMeFailure.stackTrace ?? StackTrace.current,
          ),
        );
      }

      return Left(rememberMeFailure);
    }

    final bool wasRememberMe = rememberMePreferenceResult.getOrElse(
      () => throw StateError('Expected the Remember Me preference'),
    );
    bool shouldRevokeRemoteSession = false;
    Failure? sessionReadFailure;

    if (revokeRemoteSession) {
      final Either<Failure, String> activeRefreshTokenResult =
          await secureStorageHelper.getActiveRefreshToken();
      if (activeRefreshTokenResult.isLeft()) {
        final Failure failure = activeRefreshTokenResult.swap().getOrElse(
          () =>
              throw StateError('Expected an active refresh-token read failure'),
        );
        if (failure is CacheKeyNotFoundFailure) {
          shouldRevokeRemoteSession = !wasRememberMe;
        } else {
          sessionReadFailure = failure;
        }
      } else {
        final String activeRefreshToken = activeRefreshTokenResult.getOrElse(
          () => throw StateError('Expected an active refresh token'),
        );
        if (activeRefreshToken.trim().isEmpty) {
          shouldRevokeRemoteSession = !wasRememberMe;
        } else if (!wasRememberMe) {
          shouldRevokeRemoteSession = true;
        } else {
          final Either<Failure, String> rememberedRefreshTokenResult =
              await secureStorageHelper.getRememberedRefreshToken();
          if (rememberedRefreshTokenResult.isLeft()) {
            final Failure failure = rememberedRefreshTokenResult
                .swap()
                .getOrElse(
                  () => throw StateError(
                    'Expected a remembered refresh-token read failure',
                  ),
                );
            if (failure is CacheKeyNotFoundFailure) {
              shouldRevokeRemoteSession = true;
            } else {
              sessionReadFailure = failure;
            }
          } else {
            final String rememberedRefreshToken = rememberedRefreshTokenResult
                .getOrElse(
                  () => throw StateError('Expected a saved refresh token'),
                );
            shouldRevokeRemoteSession =
                activeRefreshToken.trim() != rememberedRefreshToken.trim();
          }
        }
      }
    }

    Failure? remoteLogoutFailure;
    if (shouldRevokeRemoteSession) {
      final Either<Failure, Unit> remoteLogoutResult =
          await logoutRemoteDataSourceAbstraction.logout(
            cancelToken: cancelToken,
          );
      if (remoteLogoutResult.isLeft()) {
        remoteLogoutFailure = remoteLogoutResult.swap().getOrElse(
          () => throw StateError('Expected a remote logout failure'),
        );
      }
    }

    final Either<Failure, Unit> activeSessionCleanupResult =
        await secureStorageHelper.clearActiveSession(cacheHelper: cacheHelper);
    if (activeSessionCleanupResult.isLeft()) {
      final Failure cleanupFailure = activeSessionCleanupResult
          .swap()
          .getOrElse(
            () =>
                throw StateError('Expected an active-session cleanup failure'),
          );
      if (remoteLogoutFailure != null || sessionReadFailure != null) {
        return Left(
          CacheWriteFailure(
            message:
                'The active session could not be fully cleared after logout.',
            rawError: <String, Object?>{
              if (remoteLogoutFailure != null)
                'remoteLogoutFailure': remoteLogoutFailure,
              if (sessionReadFailure != null)
                'sessionReadFailure': sessionReadFailure,
              'sessionCleanupFailure': cleanupFailure,
            },
            stackTrace:
                remoteLogoutFailure?.stackTrace ??
                sessionReadFailure?.stackTrace ??
                cleanupFailure.stackTrace ??
                StackTrace.current,
          ),
        );
      }

      return Left(cleanupFailure);
    }

    if (sessionReadFailure != null) {
      return Left(sessionReadFailure);
    }
    if (remoteLogoutFailure != null) {
      return Left(remoteLogoutFailure);
    }

    return Right(LogoutResultEntity(wasRememberMe: wasRememberMe));
  }
}
