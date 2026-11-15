import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/repository_implementation/session_management_repository_implementation.dart';
import 'package:dio/dio.dart';

void main() {
  test('persists a remembered session sequentially', () async {
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource();
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
          remoteDataSourceAbstraction: UnusedRemoteDataSource(),
        );

    final Either<Failure, Unit> result = await repository.persistSession(
      rememberMe: true,
      refreshToken: 'test-refresh-token',
      accessToken: 'test-access-token',
    );

    expect(result.isRight(), isTrue);
    expect(localDataSource.calls, [
      'saveRefreshToken',
      'setWasRememberMe:true',
      'setSessionLoggedIn:true',
    ]);
    expect(localDataSource.savedRefreshToken, 'test-refresh-token');
    expect(localDataSource.savedWasRememberMe, isTrue);
    expect(localDataSource.savedIsLoggedIn, isTrue);
  });

  test('keeps the refresh token when Remember Me is disabled', () async {
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource();
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
          remoteDataSourceAbstraction: UnusedRemoteDataSource(),
        );

    final Either<Failure, Unit> result = await repository.persistSession(
      rememberMe: false,
      refreshToken: 'test-refresh-token',
      accessToken: 'test-access-token',
    );

    expect(result.isRight(), isTrue);
    expect(localDataSource.calls, [
      'saveRefreshToken',
      'setWasRememberMe:false',
      'setSessionLoggedIn:true',
    ]);
    expect(localDataSource.savedRefreshToken, 'test-refresh-token');
    expect(localDataSource.savedWasRememberMe, isFalse);
    expect(localDataSource.savedIsLoggedIn, isTrue);
  });

  test(
    'stops session persistence when saving the refresh token fails',
    () async {
      final UnknownFailure expectedFailure = UnknownFailure(
        message: 'refresh token storage failed',
      );
      final RecordingSessionLocalDataSource localDataSource =
          RecordingSessionLocalDataSource()
            ..refreshTokenFailure = expectedFailure;
      final SessionManagementRepositoryImplementation repository =
          SessionManagementRepositoryImplementation(
            localDataSourceAbstraction: localDataSource,
            remoteDataSourceAbstraction: UnusedRemoteDataSource(),
          );

      final Either<Failure, Unit> result = await repository.persistSession(
        rememberMe: true,
        refreshToken: 'test-refresh-token',
        accessToken: 'test-access-token',
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        same(expectedFailure),
      );
      expect(localDataSource.calls, ['saveRefreshToken']);
    },
  );

  test('preserves a typed Failure thrown by refresh-token storage', () async {
    final UnknownFailure expectedFailure = UnknownFailure(
      message: 'typed refresh-token storage failure',
    );
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource()
          ..thrownRefreshTokenFailure = expectedFailure;
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
          remoteDataSourceAbstraction: UnusedRemoteDataSource(),
        );

    final Either<Failure, Unit> result = await repository.persistSession(
      rememberMe: true,
      refreshToken: 'test-refresh-token',
      accessToken: 'test-access-token',
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      same(expectedFailure),
    );
    expect(localDataSource.calls, ['saveRefreshToken']);
  });

  test(
    'stops before marking the session when Remember Me storage fails',
    () async {
      final UnknownFailure expectedFailure = UnknownFailure(
        message: 'Remember Me storage failed',
      );
      final RecordingSessionLocalDataSource localDataSource =
          RecordingSessionLocalDataSource()
            ..rememberMeFailure = expectedFailure;
      final SessionManagementRepositoryImplementation repository =
          SessionManagementRepositoryImplementation(
            localDataSourceAbstraction: localDataSource,
            remoteDataSourceAbstraction: UnusedRemoteDataSource(),
          );

      final Either<Failure, Unit> result = await repository.persistSession(
        rememberMe: true,
        refreshToken: 'test-refresh-token',
        accessToken: 'test-access-token',
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        same(expectedFailure),
      );
      expect(localDataSource.calls, [
        'saveRefreshToken',
        'setWasRememberMe:true',
      ]);
    },
  );

  test('returns session-marker failure after earlier saves succeed', () async {
    final UnknownFailure expectedFailure = UnknownFailure(
      message: 'session marker storage failed',
    );
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource()
          ..sessionMarkerFailure = expectedFailure;
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
          remoteDataSourceAbstraction: UnusedRemoteDataSource(),
        );

    final Either<Failure, Unit> result = await repository.persistSession(
      rememberMe: false,
      refreshToken: 'test-refresh-token',
      accessToken: 'test-access-token',
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      same(expectedFailure),
    );
    expect(localDataSource.calls, [
      'saveRefreshToken',
      'setWasRememberMe:false',
      'setSessionLoggedIn:true',
    ]);
  });
}

class RecordingSessionLocalDataSource implements LocalDataSourceAbstraction {
  final List<String> calls = [];
  String? savedRefreshToken;
  bool? savedWasRememberMe;
  bool? savedIsLoggedIn;
  Failure? refreshTokenFailure;
  Failure? rememberMeFailure;
  Failure? sessionMarkerFailure;
  Failure? thrownRefreshTokenFailure;

  @override
  Future<Either<Failure, String>> getSavedRefreshToken() async =>
      Right(savedRefreshToken ?? '');

  @override
  Either<Failure, bool> getWasRememberMe() =>
      Right(savedWasRememberMe ?? false);

  @override
  Either<Failure, bool> getSessionLoggedIn() => Right(savedIsLoggedIn ?? false);

  @override
  Future<Either<Failure, Unit>> removeSavedRefreshToken() async {
    savedRefreshToken = null;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  }) async {
    calls.add('saveRefreshToken');
    final Failure? thrownFailure = thrownRefreshTokenFailure;
    if (thrownFailure != null) throw thrownFailure;
    final Failure? failure = refreshTokenFailure;
    if (failure != null) return Left(failure);
    savedRefreshToken = refreshToken;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setWasRememberMe({
    required bool wasRememberMe,
  }) async {
    calls.add('setWasRememberMe:$wasRememberMe');
    final Failure? failure = rememberMeFailure;
    if (failure != null) return Left(failure);
    savedWasRememberMe = wasRememberMe;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setSessionLoggedIn({
    required bool isLoggedIn,
  }) async {
    calls.add('setSessionLoggedIn:$isLoggedIn');
    final Failure? failure = sessionMarkerFailure;
    if (failure != null) return Left(failure);
    savedIsLoggedIn = isLoggedIn;
    return const Right(unit);
  }
}

class UnusedRemoteDataSource implements RemoteDataSourceAbstraction {
  @override
  Future<Either<Failure, Response>> refreshSession({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async =>
      Left(UnknownFailure(message: 'The refresh source is not used here'));
}
