import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/repository_implementation/session_management_repository_implementation.dart';
import 'package:dio/dio.dart';

void main() {
  test('persists a remembered session sequentially', () async {
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource();
    final RecordingSessionCacheHelper cacheHelper =
        await RecordingSessionCacheHelper.create();
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          cacheHelper: cacheHelper,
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
      'saveActiveRefreshToken',
      'saveRememberedRefreshToken',
    ]);
    expect(cacheHelper.calls, ['wasRememberMe:true', 'isLoggedIn:true']);
    expect(localDataSource.savedRefreshToken, 'test-refresh-token');
    expect(localDataSource.activeRefreshToken, 'test-refresh-token');
    expect(cacheHelper.values['wasRememberMe'], isTrue);
    expect(cacheHelper.values['isLoggedIn'], isTrue);
  });

  test('stores only the active token when Remember Me is disabled', () async {
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource();
    final RecordingSessionCacheHelper cacheHelper =
        await RecordingSessionCacheHelper.create();
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          cacheHelper: cacheHelper,
          localDataSourceAbstraction: localDataSource,
          remoteDataSourceAbstraction: UnusedRemoteDataSource(),
        );

    final Either<Failure, Unit> result = await repository.persistSession(
      rememberMe: false,
      refreshToken: 'test-refresh-token',
      accessToken: 'test-access-token',
    );

    expect(result.isRight(), isTrue);
    expect(localDataSource.calls, ['saveActiveRefreshToken']);
    expect(cacheHelper.calls, ['wasRememberMe:false', 'isLoggedIn:true']);
    expect(localDataSource.savedRefreshToken, isNull);
    expect(localDataSource.activeRefreshToken, 'test-refresh-token');
    expect(cacheHelper.values['wasRememberMe'], isFalse);
    expect(cacheHelper.values['isLoggedIn'], isTrue);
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
      final RecordingSessionCacheHelper cacheHelper =
          await RecordingSessionCacheHelper.create();
      final SessionManagementRepositoryImplementation repository =
          SessionManagementRepositoryImplementation(
            cacheHelper: cacheHelper,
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
      expect(localDataSource.calls, ['saveActiveRefreshToken']);
    },
  );

  test('preserves a typed Failure thrown by refresh-token storage', () async {
    final UnknownFailure expectedFailure = UnknownFailure(
      message: 'typed refresh-token storage failure',
    );
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource()
          ..thrownRefreshTokenFailure = expectedFailure;
    final RecordingSessionCacheHelper cacheHelper =
        await RecordingSessionCacheHelper.create();
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          cacheHelper: cacheHelper,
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
    expect(localDataSource.calls, ['saveActiveRefreshToken']);
  });

  test(
    'stops before marking the session when Remember Me storage fails',
    () async {
      final UnknownFailure expectedFailure = UnknownFailure(
        message: 'Remember Me storage failed',
      );
      final RecordingSessionLocalDataSource localDataSource =
          RecordingSessionLocalDataSource();
      final RecordingSessionCacheHelper cacheHelper =
          await RecordingSessionCacheHelper.create()
            ..rememberMeFailure = expectedFailure;
      final SessionManagementRepositoryImplementation repository =
          SessionManagementRepositoryImplementation(
            cacheHelper: cacheHelper,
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
        'saveActiveRefreshToken',
        'saveRememberedRefreshToken',
      ]);
      expect(cacheHelper.calls, ['wasRememberMe:true']);
    },
  );

  test('returns session-marker failure after earlier saves succeed', () async {
    final UnknownFailure expectedFailure = UnknownFailure(
      message: 'session marker storage failed',
    );
    final RecordingSessionLocalDataSource localDataSource =
        RecordingSessionLocalDataSource();
    final RecordingSessionCacheHelper cacheHelper =
        await RecordingSessionCacheHelper.create()
          ..sessionMarkerFailure = expectedFailure;
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          cacheHelper: cacheHelper,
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
    expect(localDataSource.calls, ['saveActiveRefreshToken']);
    expect(cacheHelper.calls, ['wasRememberMe:false', 'isLoggedIn:true']);
  });
}

class RecordingSessionLocalDataSource implements LocalDataSourceAbstraction {
  final List<String> calls = [];
  String? savedRefreshToken;
  String? activeRefreshToken;
  Failure? refreshTokenFailure;
  Failure? thrownRefreshTokenFailure;

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() async {
    final String? refreshToken = savedRefreshToken;
    if (refreshToken != null) return Right(refreshToken);
    return Left(
      CacheKeyNotFoundFailure(
        key: 'remembered_refresh_token',
        rawError: 'missing',
        stackTrace: StackTrace.current,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> removeRememberedRefreshToken() async {
    savedRefreshToken = null;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, String>> getActiveRefreshToken() async {
    final String? refreshToken = activeRefreshToken;
    if (refreshToken != null) return Right(refreshToken);
    return Left(
      CacheKeyNotFoundFailure(
        key: 'refresh_token',
        rawError: 'missing',
        stackTrace: StackTrace.current,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> removeActiveRefreshToken() async {
    activeRefreshToken = null;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  }) async {
    calls.add('saveActiveRefreshToken');
    final Failure? thrownFailure = thrownRefreshTokenFailure;
    if (thrownFailure != null) throw thrownFailure;
    final Failure? failure = refreshTokenFailure;
    if (failure != null) return Left(failure);
    activeRefreshToken = refreshToken;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  }) async {
    calls.add('saveRememberedRefreshToken');
    final Failure? failure = refreshTokenFailure;
    if (failure != null) return Left(failure);
    savedRefreshToken = refreshToken;
    return const Right(unit);
  }
}

class RecordingSessionCacheHelper extends CacheHelper {
  RecordingSessionCacheHelper({required super.sharedPreferences});

  static Future<RecordingSessionCacheHelper> create() async {
    SharedPreferences.setMockInitialValues({});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return RecordingSessionCacheHelper(sharedPreferences: preferences);
  }

  final List<String> calls = [];
  final Map<String, dynamic> values = {};
  Failure? rememberMeFailure;
  Failure? sessionMarkerFailure;

  @override
  Either<Failure, dynamic> getData({required String key}) {
    final dynamic value = values[key];
    if (values.containsKey(key)) return Right(value);
    return Left(
      CacheKeyNotFoundFailure(
        key: key,
        rawError: 'missing',
        stackTrace: StackTrace.current,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> saveData({
    required String key,
    required dynamic value,
  }) async {
    calls.add('$key:$value');
    if (key == wasRememberMe && rememberMeFailure != null) {
      return Left(rememberMeFailure!);
    }
    if (key == isLoggedIn && sessionMarkerFailure != null) {
      return Left(sessionMarkerFailure!);
    }
    values[key] = value;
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
