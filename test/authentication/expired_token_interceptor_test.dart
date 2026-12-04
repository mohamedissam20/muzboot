import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/repository_implementation/refresh_tokens_repository_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/data/repository_implementation/session_management_repository_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/expired_token_interceptor.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

void main() {
  late Dio dio;
  late _MemorySecureStorageHelper storage;
  late _MemorySessionLocalDataSource localDataSource;
  late SessionManagementRepositoryAbstraction sessionRepository;
  late _RoutingAdapter adapter;
  late List<RequestOptions> requests;
  late int logoutCalls;

  setUp(() async {
    AppConstants.accessToken = 'expired-access-token';
    AppConstants.refreshToken = 'refresh-token';
    storage = _MemorySecureStorageHelper()..token = 'refresh-token';
    requests = [];
    logoutCalls = 0;
    adapter = _RoutingAdapter((options) async {
      requests.add(options);
      return _jsonResponse(200, const <String, Object?>{});
    });
    dio = Dio()..httpClientAdapter = adapter;
    SharedPreferences.setMockInitialValues({});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final CacheHelper cacheHelper = CacheHelper(sharedPreferences: preferences);
    localDataSource = _MemorySessionLocalDataSource(storage, cacheHelper);
    sessionRepository = SessionManagementRepositoryImplementation(
      localDataSourceAbstraction: localDataSource,
    );
    final RefreshCurrentSessionUseCase refreshCurrentSessionUseCase =
        RefreshCurrentSessionUseCase(
          refreshTokensRepositoryAbstraction:
              RefreshTokensRepositoryImplementation(
                remoteDataSourceAbstraction: RemoteDataSourceImplementation(
                  dioHelper: DioHelper(dio: dio),
                ),
              ),
          sessionManagementRepositoryAbstraction: sessionRepository,
        );
    dio.interceptors.add(
      ExpiredTokenInterceptor(
        dio: dio,
        onSessionExpired: () => logoutCalls++,
        clearSessionFunction: () async {
          await sessionRepository.clearInvalidSession();
        },
        refreshSessionFunction: ({required CancelToken cancelToken}) async {
          final Either<Failure, SessionRefreshResultEntity> result =
              await refreshCurrentSessionUseCase.call(cancelToken: cancelToken);
          if (result.isLeft()) {
            return Left(
              result.swap().getOrElse(
                () => throw StateError('Expected a session-refresh failure'),
              ),
            );
          }
          final SessionRefreshResultEntity refreshedSession = result.getOrElse(
            () => throw StateError('Expected refreshed session data'),
          );
          return Right(refreshedSession.accessToken);
        },
      ),
    );
  });

  tearDown(() {
    dio.close(force: true);
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
  });

  test('refreshes once for concurrent 401s and replays each request', () async {
    adapter.handler = (options) async {
      requests.add(options);
      if (options.uri.host == 'securetoken.googleapis.com') {
        return _jsonResponse(200, {
          'access_token': 'fresh-access-token',
          'refresh_token': 'rotated-refresh-token',
          'user_id': 'user-1',
        });
      }

      final isRetry = options.extra['__token_retry__'] == true;
      return isRetry
          ? _jsonResponse(200, {'ok': true})
          : _jsonResponse(401, {
              'error': {'code': 401, 'message': 'TOKEN_EXPIRED'},
            });
    };

    final helper = DioHelper(dio: dio);
    final responses = await Future.wait([
      helper.get<Map<String, dynamic>>(
        url: 'https://api.example.test/one',
        accessToken: UserAccessToken(),
      ),
      helper.get<Map<String, dynamic>>(
        url: 'https://api.example.test/two',
        accessToken: UserAccessToken(),
      ),
    ]).timeout(const Duration(seconds: 3));

    expect(
      responses.every((response) => response.isRight()),
      isTrue,
      reason: responses
          .map(
            (response) => response.fold(
              (failure) => '${failure.runtimeType}: ${failure.message}',
              (result) => 'status ${result.statusCode}',
            ),
          )
          .join('; '),
    );
    expect(
      requests.where(
        (request) => request.uri.host == 'securetoken.googleapis.com',
      ),
      hasLength(1),
    );
    expect(
      requests.where((request) => request.extra['__token_retry__'] == true),
      hasLength(2),
    );
    expect(
      requests
          .where((request) => request.extra['__token_retry__'] == true)
          .map((request) => request.headers['Authorization'])
          .toSet(),
      {'Bearer fresh-access-token'},
    );
    expect(AppConstants.accessToken, 'fresh-access-token');
    expect(AppConstants.refreshToken, 'rotated-refresh-token');
    expect(storage.token, 'rotated-refresh-token');
    expect(logoutCalls, 0);
  });

  test('does not refresh a 401 for a request using a special token', () async {
    adapter.handler = (options) async {
      requests.add(options);
      return _jsonResponse(401, {'error': 'unauthorized'});
    };

    final response = await DioHelper(dio: dio).get<dynamic>(
      url: 'https://storage.example.test/object',
      accessToken: SpecialAccessToken('storage-token'),
    );

    expect(response.isLeft(), isTrue);
    expect(requests, hasLength(1));
    expect(requests.single.uri.host, 'storage.example.test');
    expect(logoutCalls, 0);
  });

  test(
    'does not refresh a 401 for a public request without a user token',
    () async {
      adapter.handler = (options) async {
        requests.add(options);
        return _jsonResponse(401, {'error': 'unauthorized'});
      };

      final response = await DioHelper(dio: dio).get<dynamic>(
        url: 'https://api.example.test/public',
        accessToken: NoAccessToken(),
      );

      expect(response.isLeft(), isTrue);
      expect(requests, hasLength(1));
      expect(logoutCalls, 0);
    },
  );

  test('stores the rotated token through the session repository', () async {
    storage.token = 'refresh-token';
    adapter.handler = (options) async {
      requests.add(options);
      if (options.uri.host == 'securetoken.googleapis.com') {
        return _jsonResponse(200, {
          'access_token': 'fresh-access-token',
          'refresh_token': 'rotated-refresh-token',
          'user_id': 'user-1',
        });
      }
      return options.extra['__token_retry__'] == true
          ? _jsonResponse(200, {'ok': true})
          : _jsonResponse(401, {'error': 'expired'});
    };

    final response = await DioHelper(dio: dio).get<dynamic>(
      url: 'https://api.example.test/one',
      accessToken: UserAccessToken(),
    );

    expect(response.isRight(), isTrue);
    expect(AppConstants.refreshToken, 'rotated-refresh-token');
    expect(storage.token, 'rotated-refresh-token');
  });

  test('does not retry a request more than once', () async {
    adapter.handler = (options) async {
      requests.add(options);
      if (options.uri.host == 'securetoken.googleapis.com') {
        return _jsonResponse(200, {
          'access_token': 'fresh-access-token',
          'refresh_token': 'refresh-token',
          'user_id': 'user-1',
        });
      }
      return _jsonResponse(401, {'error': 'still unauthorized'});
    };

    final response = await DioHelper(dio: dio).get<dynamic>(
      url: 'https://api.example.test/one',
      accessToken: UserAccessToken(),
    );

    expect(response.isLeft(), isTrue);
    expect(
      requests.where(
        (request) => request.uri.host == 'securetoken.googleapis.com',
      ),
      hasLength(1),
    );
    expect(
      requests.where((request) => request.uri.host == 'api.example.test'),
      hasLength(2),
    );
    expect(logoutCalls, 0);
  });

  test(
    'preserves the session after a temporary refresh service failure',
    () async {
      adapter.handler = (options) async {
        requests.add(options);
        if (options.uri.host == 'securetoken.googleapis.com') {
          return _jsonResponse(503, {'error': 'temporarily unavailable'});
        }
        return _jsonResponse(401, {'error': 'expired'});
      };

      final response = await DioHelper(dio: dio).get<dynamic>(
        url: 'https://api.example.test/one',
        accessToken: UserAccessToken(),
      );

      expect(response.isLeft(), isTrue);
      expect(AppConstants.accessToken, 'expired-access-token');
      expect(AppConstants.refreshToken, 'refresh-token');
      expect(storage.token, 'refresh-token');
      expect(logoutCalls, 0);
    },
  );

  test('rejects pending requests and clears a revoked refresh token', () async {
    adapter.handler = (options) async {
      requests.add(options);
      if (options.uri.host == 'securetoken.googleapis.com') {
        return _jsonResponse(400, {
          'error': {'code': 400, 'message': 'INVALID_REFRESH_TOKEN'},
        });
      }
      return _jsonResponse(401, {
        'error': {'code': 401, 'message': 'TOKEN_EXPIRED'},
      });
    };

    final helper = DioHelper(dio: dio);
    final responses = await Future.wait([
      helper.get<dynamic>(
        url: 'https://api.example.test/one',
        accessToken: UserAccessToken(),
      ),
      helper.get<dynamic>(
        url: 'https://api.example.test/two',
        accessToken: UserAccessToken(),
      ),
    ]).timeout(const Duration(seconds: 3));

    expect(responses.every((response) => response.isLeft()), isTrue);
    expect(
      requests.where(
        (request) => request.uri.host == 'securetoken.googleapis.com',
      ),
      hasLength(1),
    );
    expect(storage.token, isNull);
    expect(AppConstants.accessToken, isNull);
    expect(AppConstants.refreshToken, isNull);
    expect(logoutCalls, 1);
  });

  test(
    'fails an authenticated 401 promptly when no refresh token exists',
    () async {
      AppConstants.refreshToken = null;
      storage.token = null;
      adapter.handler = (options) async {
        requests.add(options);
        return _jsonResponse(401, {'error': 'unauthorized'});
      };

      final response = await DioHelper(dio: dio)
          .get<dynamic>(
            url: 'https://api.example.test/one',
            accessToken: UserAccessToken(),
          )
          .timeout(const Duration(seconds: 3));

      expect(response.isLeft(), isTrue);
      expect(requests, hasLength(1));
      expect(storage.token, isNull);
      expect(logoutCalls, 1);
    },
  );
}

ResponseBody _jsonResponse(int status, Object? data) {
  return ResponseBody.fromString(
    jsonEncode(data),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _RoutingAdapter implements HttpClientAdapter {
  _RoutingAdapter(this.handler);

  Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

class _MemorySecureStorageHelper extends SecureStorageHelper {
  _MemorySecureStorageHelper()
    : super(flutterSecureStorage: FlutterSecureStorage());

  String? token;
  String? rememberedToken;

  @override
  Future<Either<Failure, String>> getData({required String key}) async {
    final String? savedToken = key == rememberedRefreshTokenEndPoint
        ? rememberedToken
        : token;
    if (savedToken == null) {
      return Left(
        CacheKeyNotFoundFailure(
          key: key,
          rawError: 'missing',
          stackTrace: StackTrace.current,
        ),
      );
    }
    return Right(savedToken);
  }

  @override
  Future<Either<Failure, bool>> containsKey({required String key}) async =>
      Right(
        key == rememberedRefreshTokenEndPoint
            ? rememberedToken != null
            : token != null,
      );

  @override
  Future<Either<Failure, Unit>> saveData({
    required String key,
    required value,
  }) async {
    if (key == rememberedRefreshTokenEndPoint) {
      rememberedToken = value.toString();
    } else {
      token = value.toString();
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeData({required String key}) async {
    if (key == rememberedRefreshTokenEndPoint) {
      rememberedToken = null;
    } else {
      token = null;
    }
    return const Right(unit);
  }
}

class _MemorySessionLocalDataSource implements LocalDataSourceAbstraction {
  final CacheHelper cacheHelper;
  final _MemorySecureStorageHelper storage;

  _MemorySessionLocalDataSource(this.storage, this.cacheHelper);

  @override
  Either<Failure, dynamic> getLoggedInPreference() {
    return cacheHelper.getData(key: cacheHelper.isLoggedIn);
  }

  @override
  Either<Failure, dynamic> getRememberMePreference() {
    return cacheHelper.getData(key: cacheHelper.wasRememberMe);
  }

  @override
  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value}) {
    return cacheHelper.saveData(key: cacheHelper.isLoggedIn, value: value);
  }

  @override
  Future<Either<Failure, Unit>> saveRememberMePreference({
    required bool value,
  }) {
    return cacheHelper.saveData(key: cacheHelper.wasRememberMe, value: value);
  }

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return storage.getData(key: storage.rememberedRefreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  }) {
    return storage.saveData(
      key: storage.rememberedRefreshTokenEndPoint,
      value: refreshToken,
    );
  }

  @override
  Future<Either<Failure, Unit>> removeRememberedRefreshToken() {
    return storage.removeData(key: storage.rememberedRefreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, String>> getActiveRefreshToken() {
    return storage.getData(key: storage.refreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  }) {
    return storage.saveData(
      key: storage.refreshTokenEndPoint,
      value: refreshToken,
    );
  }

  @override
  Future<Either<Failure, Unit>> removeActiveRefreshToken() {
    return storage.removeData(key: storage.refreshTokenEndPoint);
  }
}
