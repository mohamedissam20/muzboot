import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session/data/repository_implementation/session_repository_implementation.dart';

void main() {
  test('persists a remembered session sequentially', () async {
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource();
    final SessionRepositoryImplementation repository =
        SessionRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
        );

    final Either<Failure, Unit> result = await repository.persistPreference(
      rememberMe: true,
      refreshToken: 'test-refresh-token',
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
    final SessionRepositoryImplementation repository =
        SessionRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
        );

    final Either<Failure, Unit> result = await repository.persistPreference(
      rememberMe: false,
      refreshToken: 'test-refresh-token',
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
      final SessionRepositoryImplementation repository =
          SessionRepositoryImplementation(
            localDataSourceAbstraction: localDataSource,
          );

      final Either<Failure, Unit> result = await repository.persistPreference(
        rememberMe: true,
        refreshToken: 'test-refresh-token',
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
    final SessionRepositoryImplementation repository =
        SessionRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
        );

    final Either<Failure, Unit> result = await repository.persistPreference(
      rememberMe: true,
      refreshToken: 'test-refresh-token',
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
      final SessionRepositoryImplementation repository =
          SessionRepositoryImplementation(
            localDataSourceAbstraction: localDataSource,
          );

      final Either<Failure, Unit> result = await repository.persistPreference(
        rememberMe: true,
        refreshToken: 'test-refresh-token',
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
    final SessionRepositoryImplementation repository =
        SessionRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
        );

    final Either<Failure, Unit> result = await repository.persistPreference(
      rememberMe: false,
      refreshToken: 'test-refresh-token',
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
