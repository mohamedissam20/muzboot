import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/repository_abstraction/refresh_tokens_repository_abstraction.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/repository_abstraction/session_management_repository_abstraction.dart';

class RefreshCurrentSessionUseCase {
  final RefreshTokensRepositoryAbstraction refreshTokensRepositoryAbstraction;
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  RefreshCurrentSessionUseCase({
    required this.refreshTokensRepositoryAbstraction,
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, SessionRefreshResultEntity>> call({
    required CancelToken cancelToken,
  }) async {
    if (cancelToken.isCancelled) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Current-session refresh was cancelled'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, String> refreshTokenResult =
        await sessionManagementRepositoryAbstraction.getActiveRefreshToken();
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

    final Either<Failure, SessionRefreshResultEntity> refreshResult =
        await refreshTokensRepositoryAbstraction.refreshSession(
          cancelToken: cancelToken,
          refreshToken: refreshToken,
        );
    if (refreshResult.isLeft()) {
      return Left(
        refreshResult.swap().getOrElse(
          () => throw StateError('Expected a session-refresh failure'),
        ),
      );
    }
    final SessionRefreshResultEntity refreshedSession = refreshResult.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );

    final Either<Failure, Unit> persistResult =
        await sessionManagementRepositoryAbstraction.persistRefreshedSession(
          currentRefreshToken: refreshToken,
          accessToken: refreshedSession.accessToken,
          rotatedRefreshToken: refreshedSession.refreshToken,
          updateRememberedAccountToken: false,
        );
    if (persistResult.isLeft()) {
      return Left(
        persistResult.swap().getOrElse(
          () => throw StateError(
            'Expected refreshed-session persistence failure',
          ),
        ),
      );
    }

    return Right(refreshedSession);
  }
}
