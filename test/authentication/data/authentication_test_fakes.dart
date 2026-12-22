import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/modules/authentication/data/data_source/local/authentication_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/authentication/data/data_source/remote/authentication_remote_data_source_abstraction.dart';

class FakeAuthenticationLocalDataSource
    implements AuthenticationLocalDataSourceAbstraction {
  final List<String> calls = <String>[];
  final List<String>? events;
  final Map<String, Failure> failures = <String, Failure>{};

  bool loggedIn = false;
  bool rememberMe = false;
  String? accessToken;
  String? activeRefreshToken;
  String? rememberedRefreshToken;

  FakeAuthenticationLocalDataSource({this.events});

  void record(String method) {
    calls.add(method);
    events?.add('local.$method');
  }

  Either<Failure, T> result<T>(String method, T value) {
    final Failure? failure = failures[method];
    if (failure != null) {
      return Left(failure);
    }
    return Right(value);
  }

  Future<Either<Failure, Unit>> save(
    String method,
    void Function() update,
  ) async {
    record(method);
    final Failure? failure = failures[method];
    if (failure != null) {
      return Left(failure);
    }
    update();
    return const Right(unit);
  }

  Either<Failure, String> readToken(String method, String? value, String key) {
    record(method);
    final Failure? failure = failures[method];
    if (failure != null) {
      return Left(failure);
    }
    if (value == null) {
      return Left(
        CacheKeyNotFoundFailure(
          key: key,
          rawError: StateError('Missing test value for $key'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    return Right(value);
  }

  Either<Failure, bool> getLoggedInPreference() {
    record('getLoggedInPreference');
    return result<bool>('getLoggedInPreference', loggedIn);
  }

  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value}) {
    return save('saveLoggedInPreference', () => loggedIn = value);
  }

  Either<Failure, bool> getRememberMePreference() {
    record('getRememberMePreference');
    return result<bool>('getRememberMePreference', rememberMe);
  }

  Future<Either<Failure, Unit>> saveRememberMePreference({
    required bool value,
  }) {
    return save('saveRememberMePreference', () => rememberMe = value);
  }

  Future<Either<Failure, Unit>> removeRememberMePreference() {
    return save('removeRememberMePreference', () => rememberMe = false);
  }

  Future<Either<Failure, String>> getRememberedRefreshToken() async {
    return readToken(
      'getRememberedRefreshToken',
      rememberedRefreshToken,
      'remembered_refresh_token',
    );
  }

  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  }) {
    return save(
      'saveRememberedRefreshToken',
      () => rememberedRefreshToken = refreshToken,
    );
  }

  Future<Either<Failure, Unit>> removeRememberedRefreshToken() {
    return save(
      'removeRememberedRefreshToken',
      () => rememberedRefreshToken = null,
    );
  }

  @override
  Future<Either<Failure, String>> getAccessTokenPreference() async {
    return readToken('getAccessTokenPreference', accessToken, 'access_token');
  }

  Future<Either<Failure, Unit>> saveAccessTokenPreference({
    required String accessToken,
  }) {
    return save(
      'saveAccessTokenPreference',
      () => this.accessToken = accessToken,
    );
  }

  Future<Either<Failure, Unit>> removeAccessTokenPreference() {
    return save('removeAccessTokenPreference', () => accessToken = null);
  }

  Future<Either<Failure, String>> getActiveRefreshToken() async {
    return readToken(
      'getActiveRefreshToken',
      activeRefreshToken,
      'refresh_token',
    );
  }

  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  }) {
    return save(
      'saveActiveRefreshToken',
      () => activeRefreshToken = refreshToken,
    );
  }

  Future<Either<Failure, Unit>> removeActiveRefreshToken() {
    return save('removeActiveRefreshToken', () => activeRefreshToken = null);
  }

  Future<Either<Failure, Unit>> logout() async {
    record('logout');
    final Either<Failure, Unit> activeRefreshTokenResult =
        await removeActiveRefreshToken();
    final Either<Failure, Unit> accessTokenResult =
        await removeAccessTokenPreference();
    final Either<Failure, Unit> loggedInResult = await saveLoggedInPreference(
      value: false,
    );

    if (activeRefreshTokenResult.isLeft()) {
      return Left(
        activeRefreshTokenResult.swap().getOrElse(
          () =>
              throw StateError('Expected active refresh-token cleanup failure'),
        ),
      );
    }
    if (accessTokenResult.isLeft()) {
      return Left(
        accessTokenResult.swap().getOrElse(
          () => throw StateError('Expected access-token cleanup failure'),
        ),
      );
    }
    if (loggedInResult.isLeft()) {
      return Left(
        loggedInResult.swap().getOrElse(
          () => throw StateError('Expected login preference cleanup failure'),
        ),
      );
    }
    return const Right(unit);
  }
}

class FakeAuthenticationCacheHelper extends CacheHelper {
  final FakeAuthenticationLocalDataSource localDataSource;

  FakeAuthenticationCacheHelper({
    required SharedPreferences sharedPreferences,
    required this.localDataSource,
  }) : super(sharedPreferences: sharedPreferences);

  Either<Failure, bool> getRememberMePreference() {
    return localDataSource.getRememberMePreference();
  }

  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value}) {
    return localDataSource.saveLoggedInPreference(value: value);
  }

  Future<Either<Failure, Unit>> saveRememberMePreference({
    required bool value,
  }) {
    return localDataSource.saveRememberMePreference(value: value);
  }

  Future<Either<Failure, Unit>> removeRememberMePreference() {
    return localDataSource.removeRememberMePreference();
  }
}

class FakeAuthenticationSecureStorageHelper extends SecureStorageHelper {
  final FakeAuthenticationLocalDataSource localDataSource;

  FakeAuthenticationSecureStorageHelper({required this.localDataSource})
    : super(flutterSecureStorage: const FlutterSecureStorage());

  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return localDataSource.getRememberedRefreshToken();
  }

  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  }) {
    return localDataSource.saveRememberedRefreshToken(
      refreshToken: refreshToken,
    );
  }

  Future<Either<Failure, Unit>> removeRememberedRefreshToken() {
    return localDataSource.removeRememberedRefreshToken();
  }

  Future<Either<Failure, Unit>> saveAccessTokenPreference({
    required String accessToken,
  }) {
    return localDataSource.saveAccessTokenPreference(accessToken: accessToken);
  }

  Future<Either<Failure, Unit>> removeAccessTokenPreference() {
    return localDataSource.removeAccessTokenPreference();
  }

  Future<Either<Failure, String>> getActiveRefreshToken() {
    return localDataSource.getActiveRefreshToken();
  }

  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  }) {
    return localDataSource.saveActiveRefreshToken(refreshToken: refreshToken);
  }

  Future<Either<Failure, Unit>> removeActiveRefreshToken() {
    return localDataSource.removeActiveRefreshToken();
  }

  @override
  Future<Either<Failure, Unit>> clearActiveSession({
    required CacheHelper cacheHelper,
  }) {
    return localDataSource.logout();
  }
}

class AuthenticationRemoteCall {
  final String method;
  final Map<String, Object?> arguments;

  const AuthenticationRemoteCall({
    required this.method,
    required this.arguments,
  });
}

class FakeAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSourceAbstraction {
  final List<AuthenticationRemoteCall> calls = <AuthenticationRemoteCall>[];
  final List<String>? events;
  final Map<String, Either<Failure, Response>> responseResults =
      <String, Either<Failure, Response>>{};
  final Map<String, Either<Failure, Unit>> unitResults =
      <String, Either<Failure, Unit>>{};

  FakeAuthenticationRemoteDataSource({this.events});

  Response<dynamic> response(Object? data, {String path = '/auth/v1/test'}) {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: path),
      data: data,
    );
  }

  Map<String, dynamic> sessionJson({
    String accessToken = 'test-access-token',
    String refreshToken = 'test-refresh-token',
    String userId = 'test-user-id',
    bool isAnonymous = false,
  }) {
    return <String, dynamic>{
      'access_token': accessToken,
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': 1900000000,
      'refresh_token': refreshToken,
      'user': <String, dynamic>{
        'id': userId,
        'email': 'person@example.test',
        'email_confirmed_at': '2026-01-01T00:00:00Z',
        'is_anonymous': isAnonymous,
      },
    };
  }

  Map<String, dynamic> userJson({String userId = 'test-user-id'}) {
    return <String, dynamic>{
      'id': userId,
      'email': 'person@example.test',
      'email_confirmed_at': '2026-01-01T00:00:00Z',
    };
  }

  void record(String method, Map<String, Object?> arguments) {
    calls.add(AuthenticationRemoteCall(method: method, arguments: arguments));
    events?.add('remote.$method');
  }

  Future<Either<Failure, Response>> responseResult(
    String method,
    Map<String, Object?> arguments, {
    Object? defaultData,
  }) async {
    record(method, arguments);
    return responseResults[method] ?? Right(response(defaultData));
  }

  Future<Either<Failure, Unit>> unitResult(
    String method,
    Map<String, Object?> arguments,
  ) async {
    record(method, arguments);
    return unitResults[method] ?? const Right(unit);
  }

  @override
  Future<Either<Failure, Response>> login({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) {
    return responseResult('login', <String, Object?>{
      'email': email,
      'password': password,
      'cancelToken': cancelToken,
    }, defaultData: sessionJson());
  }

  @override
  Future<Either<Failure, Response>> createAccount({
    required String email,
    required String password,
    required String registrationAttemptId,
    required CancelToken cancelToken,
  }) {
    return responseResult(
      'createAccount',
      <String, Object?>{
        'email': email,
        'password': password,
        'registrationAttemptId': registrationAttemptId,
        'cancelToken': cancelToken,
      },
      defaultData: <String, dynamic>{'user': userJson()},
    );
  }

  @override
  Future<Either<Failure, Response>> signInAnonymously({
    required CancelToken cancelToken,
  }) {
    return responseResult('signInAnonymously', <String, Object?>{
      'cancelToken': cancelToken,
    }, defaultData: sessionJson(isAnonymous: true));
  }

  @override
  Future<Either<Failure, Response>> resendSignupConfirmation({
    required String email,
    String? redirectTo,
    required CancelToken cancelToken,
  }) {
    return responseResult('resendSignupConfirmation', <String, Object?>{
      'email': email,
      'redirectTo': redirectTo,
      'cancelToken': cancelToken,
    }, defaultData: <String, dynamic>{});
  }

  @override
  Future<Either<Failure, Response>> verifyOtp({
    required String email,
    required String otp,
    required String type,
    required CancelToken cancelToken,
  }) {
    return responseResult('verifyOtp', <String, Object?>{
      'email': email,
      'otp': otp,
      'type': type,
      'cancelToken': cancelToken,
    }, defaultData: sessionJson());
  }

  @override
  Future<Either<Failure, Response>> requestPasswordRecovery({
    required String email,
    String? redirectTo,
    required CancelToken cancelToken,
  }) {
    return responseResult('requestPasswordRecovery', <String, Object?>{
      'email': email,
      'redirectTo': redirectTo,
      'cancelToken': cancelToken,
    }, defaultData: <String, dynamic>{});
  }

  @override
  Future<Either<Failure, Response>> resetPassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return responseResult('resetPassword', <String, Object?>{
      'password': password,
      'accessToken': accessToken,
      'cancelToken': cancelToken,
    }, defaultData: userJson());
  }

  @override
  Future<Either<Failure, Unit>> logout({required CancelToken cancelToken}) {
    return unitResult('logout', <String, Object?>{'cancelToken': cancelToken});
  }
}

Failure authenticationTestFailure([String message = 'test failure']) {
  return UnknownFailure(
    message: message,
    rawError: StateError(message),
    stackTrace: StackTrace.current,
  );
}
