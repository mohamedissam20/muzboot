import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failures.dart';

class TokenManagerInterceptor extends Interceptor {
  static const String retryExtraKey = '__token_retry__';

  final Dio dio;

  /// Must read Authentication's secure local source on every request.
  final Future<Either<Failure, String>> Function()? getStoredAccessTokenUseCase;

  /// Must persist refreshed access and refresh tokens before returning success.
  final Future<Either<Failure, Unit>> Function({required CancelToken cancelToken})? refreshAccessTokenUseCase;
  final void Function(Failure failure)? onAuthenticationExpired;

  Future<Either<Failure, Unit>>? refreshTask;
  CancelToken? refreshCancelToken;

  TokenManagerInterceptor({required this.dio, this.getStoredAccessTokenUseCase, this.refreshAccessTokenUseCase, this.onAuthenticationExpired});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final Object? jwtExtra = options.extra[DioHelper.jwtExtraKey];
    final JwtType jwt = jwtExtra is JwtType ? jwtExtra : JwtType.non;

    if (jwt == JwtType.special) {
      final Object? tokenExtra = options.extra[DioHelper.tokenExtraKey];
      if (tokenExtra is! String || tokenExtra.trim().isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'A special JWT was selected, but no token was provided.', code: 'JWT_TOKEN_REQUIRED'), handler);
        return;
      }
      setHeader(options.headers, 'Authorization', 'Bearer ${tokenExtra.trim()}');
    }

    if (jwt == JwtType.stored) {
      final Future<Either<Failure, String>> Function()? getAccessTokenUseCase = getStoredAccessTokenUseCase;
      if (getAccessTokenUseCase == null) {
        rejectWithFailure(options, const UnknownFailure(message: 'Stored JWT authentication is not configured. Connect the Authentication access-token use case.', code: 'JWT_ACCESS_TOKEN_USE_CASE_NOT_CONFIGURED'), handler);
        return;
      }

      final Either<Failure, String> accessTokenResult = await getAccessTokenUseCase();
      if (accessTokenResult.isLeft()) {
        rejectWithFailure(options, accessTokenResult.swap().getOrElse(() => throw StateError('Expected an access-token failure')), handler);
        return;
      }

      final String accessToken = accessTokenResult.getOrElse(() => throw StateError('Expected a stored access token'));
      if (accessToken.trim().isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'The stored access token is empty.', code: 'JWT_ACCESS_TOKEN_EMPTY'), handler);
        return;
      }
      setHeader(options.headers, 'Authorization', 'Bearer ${accessToken.trim()}');
    }

    final Object? apiKeyExtra = options.extra[DioHelper.apiKeyExtraKey];
    if (apiKeyExtra != null && apiKeyExtra is! ApiKeyType) {
      rejectWithFailure(options, const UnknownFailure(message: 'The API key mode in request extras is invalid.', code: 'API_KEY_TYPE_INVALID'), handler);
      return;
    }

    if (apiKeyExtra == ApiKeyType.stored) {
      final String storedApiKey = ServerEndPoints.storedApiKey.trim();
      if (storedApiKey.isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'A stored API key was requested, but API_KEY is not configured.', code: 'API_KEY_NOT_CONFIGURED'), handler);
        return;
      }
      setHeader(options.headers, 'apikey', storedApiKey);
    }

    if (apiKeyExtra == ApiKeyType.special) {
      final Object? apiKeyMapExtra = options.extra[DioHelper.apiKeyMapExtraKey];
      if (apiKeyMapExtra is! Map) {
        rejectWithFailure(options, const UnknownFailure(message: 'A special API key was selected, but its header map was not provided.', code: 'API_KEY_MAP_REQUIRED'), handler);
        return;
      }

      final Map<Object?, Object?> apiKeyMap = Map<Object?, Object?>.from(apiKeyMapExtra);
      if (apiKeyMap.isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'The special API key header map is empty.', code: 'API_KEY_MAP_EMPTY'), handler);
        return;
      }

      for (final MapEntry<Object?, Object?> entry in apiKeyMap.entries) {
        if (entry.key is! String || entry.value is! String || (entry.key as String).trim().isEmpty || (entry.value as String).trim().isEmpty) {
          rejectWithFailure(options, const UnknownFailure(message: 'Every special API key entry needs a non-empty header name and value.', code: 'API_KEY_MAP_INVALID'), handler);
          return;
        }
        setHeader(options.headers, (entry.key as String).trim(), (entry.value as String).trim());
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401 || err.requestOptions.extra[DioHelper.jwtExtraKey] != JwtType.stored || err.requestOptions.extra[DioHelper.refreshSessionRequestExtraKey] == true || err.requestOptions.extra[retryExtraKey] == true || !isReplayable(err.requestOptions)) {
      handler.next(err);
      return;
    }

    final Future<Either<Failure, Unit>> Function({required CancelToken cancelToken})? refreshUseCase = refreshAccessTokenUseCase;
    if (refreshUseCase == null) {
      handler.next(err);
      return;
    }

    final Either<Failure, Unit> refreshResult = await refreshAccessToken(refreshUseCase);
    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(() => throw StateError('Expected an access-token refresh failure'));
      if (isTerminalRefreshFailure(failure)) {
        onAuthenticationExpired?.call(failure);
      }
      handler.reject(DioException(requestOptions: err.requestOptions, response: err.response, error: failure, type: DioExceptionType.unknown));
      return;
    }

    err.requestOptions.extra[retryExtraKey] = true;
    try {
      final Response<dynamic> response = await dio.fetch<dynamic>(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.reject(retryError);
    }
  }

  Future<Either<Failure, Unit>> refreshAccessToken(Future<Either<Failure, Unit>> Function({required CancelToken cancelToken}) refreshUseCase) {
    refreshCancelToken ??= CancelToken();
    refreshTask ??= refreshUseCase(cancelToken: refreshCancelToken!).whenComplete(() {
      refreshCancelToken?.cancel();
      refreshCancelToken = null;
      refreshTask = null;
    });
    return refreshTask!;
  }

  bool isReplayable(RequestOptions options) {
    final dynamic data = options.data;
    return data is! FormData && data is! Stream && data is! MultipartFile;
  }

  bool isTerminalRefreshFailure(Failure failure) {
    if (failure is RefreshTokenInvalidFailure ||
        failure is SessionExpiredFailure ||
        failure is CacheKeyNotFoundFailure ||
        failure is CacheCorruptedFailure) {
      return true;
    }

    if (failure is CacheWriteFailure && failure.rawError is Map) {
      final Object? refreshFailure = failure.rawError['refreshFailure'];
      return refreshFailure is Failure &&
          isTerminalRefreshFailure(refreshFailure);
    }

    return false;
  }

  void setHeader(Map<String, dynamic> headers, String name, String value) {
    final List<String> existingNames = headers.keys.toList();
    for (final String existingName in existingNames) {
      if (existingName.toLowerCase() == name.toLowerCase()) {
        headers.remove(existingName);
      }
    }
    headers[name] = value;
  }

  void rejectWithFailure(RequestOptions options, Failure failure, RequestInterceptorHandler handler) {
    handler.reject(DioException(requestOptions: options, error: failure, type: DioExceptionType.unknown));
  }
}
