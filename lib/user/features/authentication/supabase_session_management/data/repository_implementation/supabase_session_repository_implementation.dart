import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/supabase_failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

class SupabaseSessionRepositoryImplementation
    implements SupabaseSessionRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SupabaseSessionEntity? currentSession;
  Future<Either<Failure, SupabaseSessionEntity>>? activeRefresh;

  SupabaseSessionRepositoryImplementation({
    required this.localDataSourceAbstraction,
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> persistSession({
    required SupabaseSessionEntity session,
    required CancelToken cancelToken,
  }) async {
    if (cancelToken.isCancelled) {
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.revokeCurrentSession(
          accessToken: session.accessToken,
          cancelToken: cleanupToken,
        );
      } finally {
        cleanupToken.cancel();
      }
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Session persistence was cancelled'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, Unit> saveResult = await localDataSourceAbstraction
        .saveRefreshToken(refreshToken: session.refreshToken);
    if (saveResult.isLeft()) {
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.revokeCurrentSession(
          accessToken: session.accessToken,
          cancelToken: cleanupToken,
        );
      } finally {
        cleanupToken.cancel();
      }
      return Left(
        saveResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token storage failure'),
        ),
      );
    }

    currentSession = session;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity?>> restoreSession({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String?> tokenResult =
        await localDataSourceAbstraction.getRefreshToken();
    if (tokenResult.isLeft()) {
      return Left(
        tokenResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token read failure'),
        ),
      );
    }

    final String? refreshToken = tokenResult.getOrElse(() => null);
    if (refreshToken == null) return const Right(null);

    final Either<Failure, SupabaseSessionEntity> refreshResult =
        await refreshSession(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );
    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(
        () => throw StateError('Expected a session-refresh failure'),
      );
      if (failure is RefreshTokenInvalidFailure ||
          failure is InvalidCredentialFailure ||
          failure is UnauthenticatedFailure) {
        final Either<Failure, Unit> removeResult =
            await localDataSourceAbstraction.removeRefreshToken();
        if (removeResult.isLeft()) {
          return Left(
            removeResult.swap().getOrElse(
              () => throw StateError('Expected session cleanup failure'),
            ),
          );
        }
        currentSession = null;
        return const Right(null);
      }
      return Left(failure);
    }

    return Right(
      refreshResult.getOrElse(
        () => throw StateError('Expected a refreshed session'),
      ),
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> getValidSession({
    required CancelToken cancelToken,
  }) async {
    final SupabaseSessionEntity? session = currentSession;
    if (session != null &&
        session.expiresAt.isAfter(
          DateTime.now().add(const Duration(seconds: 45)),
        )) {
      return Right(session);
    }

    final Either<Failure, String?> tokenResult =
        await localDataSourceAbstraction.getRefreshToken();
    if (tokenResult.isLeft()) {
      return Left(
        tokenResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token read failure'),
        ),
      );
    }

    final String? refreshToken = tokenResult.getOrElse(() => null);
    if (refreshToken == null) {
      return Left(
        UnauthenticatedFailure(
          rawError: StateError('No Supabase refresh token is stored'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    return refreshSession(refreshToken: refreshToken, cancelToken: cancelToken);
  }

  Future<Either<Failure, SupabaseSessionEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Future<Either<Failure, SupabaseSessionEntity>>? existingRefresh =
        activeRefresh;
    if (existingRefresh != null) return existingRefresh;

    final Future<Either<Failure, SupabaseSessionEntity>> refreshFuture =
        refreshAndPersistSession(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );
    activeRefresh = refreshFuture;

    try {
      return await refreshFuture;
    } finally {
      if (identical(activeRefresh, refreshFuture)) activeRefresh = null;
    }
  }

  Future<Either<Failure, SupabaseSessionEntity>> refreshAndPersistSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SupabaseSessionEntity> refreshResult =
        await remoteDataSourceAbstraction.refreshSession(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );
    if (refreshResult.isLeft()) {
      final Failure rawFailure = refreshResult.swap().getOrElse(
        () => throw StateError('Expected a session-refresh failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: rawFailure,
          context: SupabaseFailureContext.sessionRefresh,
        ),
      );
    }

    final SupabaseSessionEntity refreshedSession = refreshResult.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );
    final Either<Failure, Unit> saveResult = await localDataSourceAbstraction
        .saveRefreshToken(refreshToken: refreshedSession.refreshToken);
    if (saveResult.isLeft()) {
      currentSession = null;
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.revokeCurrentSession(
          accessToken: refreshedSession.accessToken,
          cancelToken: cleanupToken,
        );
        await localDataSourceAbstraction.removeRefreshToken();
      } finally {
        cleanupToken.cancel();
      }
      return Left(
        saveResult.swap().getOrElse(
          () => throw StateError('Expected refresh-token rotation failure'),
        ),
      );
    }

    currentSession = refreshedSession;
    return Right(refreshedSession);
  }

  @override
  Future<Either<Failure, Unit>> revokeUnpersistedSession({
    required SupabaseSessionEntity session,
  }) async {
    final CancelToken cleanupToken = CancelToken();
    try {
      return await remoteDataSourceAbstraction.revokeCurrentSession(
        accessToken: session.accessToken,
        cancelToken: cleanupToken,
      );
    } finally {
      cleanupToken.cancel();
    }
  }

  @override
  Future<Either<Failure, SupabaseLogoutResultEntity>> logout({
    required CancelToken cancelToken,
  }) async {
    final SupabaseSessionEntity? session = currentSession;
    bool remoteRevocationConfirmed = false;

    if (session != null) {
      final Either<Failure, Unit> revokeResult =
          await remoteDataSourceAbstraction.revokeCurrentSession(
            accessToken: session.accessToken,
            cancelToken: cancelToken,
          );
      remoteRevocationConfirmed = revokeResult.isRight();
    }

    final Either<Failure, Unit> removeResult = await localDataSourceAbstraction
        .removeRefreshToken();
    if (removeResult.isLeft()) {
      return Left(
        removeResult.swap().getOrElse(
          () => throw StateError('Expected local session cleanup failure'),
        ),
      );
    }

    currentSession = null;
    return Right(
      SupabaseLogoutResultEntity(
        remoteRevocationConfirmed: remoteRevocationConfirmed,
      ),
    );
  }
}
