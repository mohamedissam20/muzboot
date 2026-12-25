import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/user_profile_entity.dart';
import 'package:shopping/user/modules/application/data/data_source/local/application_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/data/data_source/remote/application_remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/modules/application/domain/repository_abstraction/application_repository_abstraction.dart';

class ApplicationRepositoryImplementation
    implements ApplicationRepositoryAbstraction {
  final ApplicationLocalDataSourceAbstraction
  applicationLocalDataSourceAbstraction;
  final ApplicationRemoteDataSourceAbstraction
  applicationRemoteDataSourceAbstraction;

  const ApplicationRepositoryImplementation({
    required this.applicationLocalDataSourceAbstraction,
    required this.applicationRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, UserProfileEntity>> getUserProfile({
    required AuthenticationUserEntity authenticationUserEntity,
    required CancelToken cancelToken,
  }) async {
    if (authenticationUserEntity.id.trim().isEmpty) {
      return Left(
        InvalidResponseFailure(
          message: 'The authenticated user is missing a user id.',
          rawError: StateError('AuthenticationUserEntity.id is empty'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, Response> responseResult =
        await applicationRemoteDataSourceAbstraction.getUserProfile(
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected a user profile request failure'),
        ),
      );
    }

    final Response response = responseResult.getOrElse(
      () => throw StateError('Expected a user profile response'),
    );
    final int? statusCode = response.statusCode;
    if (statusCode == null || statusCode < 200 || statusCode >= 300) {
      return Left(
        InvalidResponseFailure(
          message: 'The server returned an invalid user profile response.',
          rawError: response,
          stackTrace: StackTrace.current,
        ),
      );
    }

    return Left(
      UnknownFailure(
        message:
            'The user profile response format has not been configured yet.',
        rawError: response.data,
        stackTrace: StackTrace.current,
      ),
    );
  }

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

    final Either<Failure, bool> rememberMePreferenceResult =
        applicationLocalDataSourceAbstraction.getRememberMePreference();
    if (rememberMePreferenceResult.isLeft()) {
      final Failure rememberMeFailure = rememberMePreferenceResult
          .swap()
          .getOrElse(
            () => throw StateError('Expected a Remember Me preference failure'),
          );
      final Either<Failure, Unit> activeSessionCleanupResult =
          await applicationLocalDataSourceAbstraction.clearActiveSession();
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

      return Right(
        LogoutResultEntity(
          wasRememberMe: false,
          warningFailure: rememberMeFailure,
        ),
      );
    }

    final bool wasRememberMe = rememberMePreferenceResult.getOrElse(
      () => throw StateError('Expected the Remember Me preference'),
    );
    bool shouldRevokeRemoteSession = false;
    Failure? sessionReadFailure;

    if (revokeRemoteSession) {
      final Either<Failure, String> activeRefreshTokenResult =
          await applicationLocalDataSourceAbstraction.getActiveRefreshToken();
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
              await applicationLocalDataSourceAbstraction
                  .getRememberedRefreshToken();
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
      final Either<Failure, Response> remoteLogoutResult =
          await applicationRemoteDataSourceAbstraction.logout(
            cancelToken: cancelToken,
          );
      if (remoteLogoutResult.isLeft()) {
        remoteLogoutFailure = remoteLogoutResult.swap().getOrElse(
          () => throw StateError('Expected a remote logout failure'),
        );
      } else {
        final Response response = remoteLogoutResult.getOrElse(
          () => throw StateError('Expected a remote logout response'),
        );
        final int? statusCode = response.statusCode;
        if (statusCode == null || statusCode < 200 || statusCode >= 300) {
          remoteLogoutFailure = InvalidResponseFailure(
            message: 'Logout returned an invalid server response',
            rawError: response,
            stackTrace: StackTrace.current,
          );
        }
      }
    }

    final Either<Failure, Unit> activeSessionCleanupResult =
        await applicationLocalDataSourceAbstraction.clearActiveSession();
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

    return Right(
      LogoutResultEntity(
        wasRememberMe: wasRememberMe,
        warningFailure: sessionReadFailure ?? remoteLogoutFailure,
      ),
    );
  }
}
