import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';

enum JwtType { non, stored, special }

/// API-key authentication is opt-in; omit the `apiKey` argument when unneeded.
enum ApiKeyType { stored, special }

class DioHelper {
  static const String jwtExtraKey = 'jwt';
  static const String tokenExtraKey = 'token';
  static const String apiKeyExtraKey = 'apiKey';
  static const String apiKeyMapExtraKey = 'apiKeyMap';
  static const String refreshSessionRequestExtraKey = '__is_refresh_call__';

  final Dio dio;

  const DioHelper({required this.dio});

  /// Opens a server-sent event request without buffering its response body.
  Future<Either<Failure, Response<ResponseBody>>> stream({
    required String url,
    Map<String, dynamic>? queryParameters,
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final Response<ResponseBody> response = await dio.get<ResponseBody>(
        url,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: mergeOptions(
          (options ?? Options()).copyWith(
            responseType: ResponseType.stream,
            receiveTimeout: Duration.zero,
          ),
          jwt: jwt,
          apiKey: apiKey,
          token: token,
          apiKeyMap: apiKeyMap,
        ),
      );
      return Right(response);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Options mergeOptions(
    Options? options, {
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
  }) {
    final Map<String, dynamic> extra = Map<String, dynamic>.from(
      options?.extra ?? {},
    );

    extra[jwtExtraKey] = jwt;
    if (apiKey == null) {
      extra.remove(apiKeyExtraKey);
      extra.remove(apiKeyMapExtraKey);
    } else {
      extra[apiKeyExtraKey] = apiKey;
    }

    if (jwt == JwtType.special && token != null) {
      extra[tokenExtraKey] = token;
    } else {
      extra.remove(tokenExtraKey);
    }

    if (apiKey == ApiKeyType.special && apiKeyMap != null) {
      extra[apiKeyMapExtraKey] = apiKeyMap;
    } else {
      extra.remove(apiKeyMapExtraKey);
    }

    return (options ?? Options()).copyWith(extra: extra);
  }

  /// Result-based GET request for migrated features.
  Future<Either<Failure, Response<T>>> get<T>({
    required String url,
    Map<String, dynamic>? queryParameters,
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return request<T>(
      () => dio.get<T>(
        url,
        queryParameters: queryParameters,
        options: mergeOptions(
          options,
          jwt: jwt,
          apiKey: apiKey,
          token: token,
          apiKeyMap: apiKeyMap,
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based POST request for migrated features.
  Future<Either<Failure, Response<T>>> post<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return request<T>(
      () => dio.post<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: mergeOptions(
          options,
          jwt: jwt,
          apiKey: apiKey,
          token: token,
          apiKeyMap: apiKeyMap,
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PUT request for migrated features.
  Future<Either<Failure, Response<T>>> put<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return request<T>(
      () => dio.put<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: mergeOptions(
          options,
          jwt: jwt,
          apiKey: apiKey,
          token: token,
          apiKeyMap: apiKeyMap,
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PATCH request for migrated features.
  Future<Either<Failure, Response<T>>> patch<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return request<T>(
      () => dio.patch<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: mergeOptions(
          options,
          jwt: jwt,
          apiKey: apiKey,
          token: token,
          apiKeyMap: apiKeyMap,
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based DELETE request for migrated features.
  Future<Either<Failure, Response<T>>> delete<T>({
    required String url,
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return request<T>(
      () => dio.delete<T>(
        url,
        options: mergeOptions(
          options,
          jwt: jwt,
          apiKey: apiKey,
          token: token,
          apiKeyMap: apiKeyMap,
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Either<Failure, Response<T>>> request<T>(
    Future<Response<T>> Function() requestCallable,
  ) async {
    try {
      final Response<T> response = await requestCallable();
      return Right(response);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }
}
