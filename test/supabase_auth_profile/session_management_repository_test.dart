import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/repository_implementation/supabase_session_repository_implementation.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

import 'test_doubles.dart';

void main() {
  group('Supabase session repository', () {
    test(
      'successful refresh rotates stored token and updates memory',
      () async {
        final SupabaseSessionEntity refreshedSession = SupabaseSessionEntity(
          accessToken: 'new-access-test',
          refreshToken: 'new-refresh-test',
          userId: 'user-test',
          expiresAt: DateTime.utc(2030, 1, 1),
          providers: const <String>['email'],
        );
        final FakeSessionLocalDataSource localDataSource =
            FakeSessionLocalDataSource()..refreshToken = 'old-refresh-test';
        final FakeSessionRemoteDataSource remoteDataSource =
            FakeSessionRemoteDataSource()
              ..refreshResult = Right(refreshedSession);
        final SupabaseSessionRepositoryImplementation repository =
            createRepository(localDataSource, remoteDataSource);

        final Either<Failure, SupabaseSessionEntity?> result = await repository
            .restoreSession(cancelToken: CancelToken());

        expect(result.getOrElse(() => null), same(refreshedSession));
        expect(remoteDataSource.refreshCalls, 1);
        expect(localDataSource.refreshToken, 'new-refresh-test');
        expect(repository.currentSession, same(refreshedSession));
      },
    );

    test('secure-storage read failure stops before refresh request', () async {
      final Failure readFailure = UnknownFailure(
        message: 'simulated secure-storage read failure',
        rawError: StateError('storage read failed'),
        stackTrace: StackTrace.current,
      );
      final FakeSessionLocalDataSource localDataSource =
          FakeSessionLocalDataSource()..readResult = Left(readFailure);
      final FakeSessionRemoteDataSource remoteDataSource =
          FakeSessionRemoteDataSource();
      final SupabaseSessionRepositoryImplementation repository =
          createRepository(localDataSource, remoteDataSource);

      final Either<Failure, SupabaseSessionEntity?> result = await repository
          .restoreSession(cancelToken: CancelToken());

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(readFailure),
      );
      expect(remoteDataSource.refreshCalls, 0);
      expect(localDataSource.removeCalls, 0);
    });

    test(
      'invalid refresh clears the stored token and resolves signed out',
      () async {
        final FakeSessionLocalDataSource localDataSource =
            FakeSessionLocalDataSource()..refreshToken = 'stored-refresh';
        final FakeSessionRemoteDataSource remoteDataSource =
            FakeSessionRemoteDataSource()
              ..refreshResult = Left(
                failureWithResponse(
                  statusCode: 401,
                  errorCode: 'invalid_refresh_token',
                ),
              );
        final SupabaseSessionRepositoryImplementation repository =
            createRepository(localDataSource, remoteDataSource);

        final Either<Failure, SupabaseSessionEntity?> result = await repository
            .restoreSession(cancelToken: CancelToken());

        expect(result.isRight(), isTrue);
        expect(result.getOrElse(() => testSession()), isNull);
        expect(localDataSource.removeCalls, 1);
        expect(repository.currentSession, isNull);
      },
    );

    test('temporary refresh failure retains the saved token', () async {
      final Failure networkFailure = NetworkFailure(
        rawError: StateError('simulated offline'),
        stackTrace: StackTrace.current,
      );
      final FakeSessionLocalDataSource localDataSource =
          FakeSessionLocalDataSource()..refreshToken = 'stored-refresh';
      final FakeSessionRemoteDataSource remoteDataSource =
          FakeSessionRemoteDataSource()..refreshResult = Left(networkFailure);
      final SupabaseSessionRepositoryImplementation repository =
          createRepository(localDataSource, remoteDataSource);

      final Either<Failure, SupabaseSessionEntity?> result = await repository
          .restoreSession(cancelToken: CancelToken());

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => networkFailure),
        same(networkFailure),
      );
      expect(localDataSource.refreshToken, 'stored-refresh');
      expect(localDataSource.removeCalls, 0);
    });

    test(
      'failed refresh-token persistence revokes the new remote session',
      () async {
        final Failure storageFailure = UnknownFailure(
          message: 'simulated secure storage failure',
          rawError: StateError('storage write failed'),
          stackTrace: StackTrace.current,
        );
        final FakeSessionLocalDataSource localDataSource =
            FakeSessionLocalDataSource()..saveResult = Left(storageFailure);
        final FakeSessionRemoteDataSource remoteDataSource =
            FakeSessionRemoteDataSource();
        final SupabaseSessionRepositoryImplementation repository =
            createRepository(localDataSource, remoteDataSource);
        final SupabaseSessionEntity session = testSession();

        final Either<Failure, Unit> result = await repository.persistSession(
          session: session,
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => storageFailure),
          same(storageFailure),
        );
        expect(remoteDataSource.revokeCalls, 1);
        expect(remoteDataSource.lastRevokedAccessToken, session.accessToken);
        expect(repository.currentSession, isNull);
      },
    );

    test(
      'logout clears local session even when remote revocation fails',
      () async {
        final FakeSessionLocalDataSource localDataSource =
            FakeSessionLocalDataSource();
        final FakeSessionRemoteDataSource remoteDataSource =
            FakeSessionRemoteDataSource()
              ..revokeResult = Left(
                UnknownFailure(
                  message: 'simulated revoke failure',
                  rawError: StateError('offline'),
                  stackTrace: StackTrace.current,
                ),
              );
        final SupabaseSessionRepositoryImplementation repository =
            createRepository(localDataSource, remoteDataSource);
        await repository.persistSession(
          session: testSession(),
          cancelToken: CancelToken(),
        );

        final Either<Failure, SupabaseLogoutResultEntity> result =
            await repository.logout(cancelToken: CancelToken());

        expect(result.isRight(), isTrue);
        expect(localDataSource.removeCalls, 1);
        expect(repository.currentSession, isNull);
        expect(remoteDataSource.revokeCalls, 1);
        expect(
          result
              .getOrElse(() => throw StateError('Expected logout result'))
              .remoteRevocationConfirmed,
          isFalse,
        );
      },
    );

    test(
      'local logout failure is returned and in-memory session is retained',
      () async {
        final Failure storageFailure = UnknownFailure(
          message: 'simulated token removal failure',
          rawError: StateError('storage remove failed'),
          stackTrace: StackTrace.current,
        );
        final FakeSessionLocalDataSource localDataSource =
            FakeSessionLocalDataSource()..removeResult = Left(storageFailure);
        final FakeSessionRemoteDataSource remoteDataSource =
            FakeSessionRemoteDataSource();
        final SupabaseSessionRepositoryImplementation repository =
            createRepository(localDataSource, remoteDataSource);
        final SupabaseSessionEntity session = testSession();
        await repository.persistSession(
          session: session,
          cancelToken: CancelToken(),
        );

        final Either<Failure, SupabaseLogoutResultEntity> result =
            await repository.logout(cancelToken: CancelToken());

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => storageFailure),
          same(storageFailure),
        );
        expect(repository.currentSession, same(session));
      },
    );
  });
}

SupabaseSessionRepositoryImplementation createRepository(
  FakeSessionLocalDataSource localDataSource,
  FakeSessionRemoteDataSource remoteDataSource,
) => SupabaseSessionRepositoryImplementation(
  localDataSourceAbstraction: localDataSource,
  remoteDataSourceAbstraction: remoteDataSource,
);

Failure failureWithResponse({
  required int statusCode,
  required String errorCode,
}) {
  final RequestOptions requestOptions = RequestOptions(path: '/auth/v1/token');
  return UnknownFailure(
    message: 'simulated Supabase response',
    rawError: DioException(
      requestOptions: requestOptions,
      response: Response<dynamic>(
        requestOptions: requestOptions,
        statusCode: statusCode,
        data: <String, dynamic>{'error_code': errorCode},
      ),
    ),
    stackTrace: StackTrace.current,
  );
}

class FakeSessionLocalDataSource implements LocalDataSourceAbstraction {
  String? refreshToken;
  Either<Failure, String?> readResult = const Right(null);
  Either<Failure, Unit> saveResult = const Right(unit);
  Either<Failure, Unit> removeResult = const Right(unit);
  int saveCalls = 0;
  int removeCalls = 0;

  @override
  Future<Either<Failure, String?>> getRefreshToken() async {
    if (readResult.isLeft()) {
      return Left(
        readResult.swap().getOrElse(
          () => throw StateError('Expected refresh-token read failure'),
        ),
      );
    }
    return Right(refreshToken);
  }

  @override
  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  }) async {
    saveCalls++;
    if (saveResult.isRight()) this.refreshToken = refreshToken;
    return saveResult;
  }

  @override
  Future<Either<Failure, Unit>> removeRefreshToken() async {
    removeCalls++;
    if (removeResult.isRight()) refreshToken = null;
    return removeResult;
  }
}

class FakeSessionRemoteDataSource implements RemoteDataSourceAbstraction {
  Either<Failure, SupabaseSessionEntity> refreshResult = Right(testSession());
  Either<Failure, Unit> revokeResult = const Right(unit);
  int refreshCalls = 0;
  int revokeCalls = 0;
  String? lastRevokedAccessToken;

  @override
  Future<Either<Failure, SupabaseSessionEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    refreshCalls++;
    return refreshResult;
  }

  @override
  Future<Either<Failure, Unit>> revokeCurrentSession({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    revokeCalls++;
    lastRevokedAccessToken = accessToken;
    return revokeResult;
  }
}
