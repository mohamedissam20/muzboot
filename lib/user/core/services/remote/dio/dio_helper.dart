import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';

class DioHelper {
  static const String jwtExtraKey = dioJwtExtraKey;
  static const String tokenExtraKey = dioTokenExtraKey;
  static const String apiKeyExtraKey = dioApiKeyExtraKey;
  static const String apiKeyMapExtraKey = dioApiKeyMapExtraKey;
  static const String refreshSessionRequestExtraKey = dioRefreshSessionRequestExtraKey;
  static const String retryExtraKey = dioRetryExtraKey;

  final Dio dio;

  const DioHelper({required this.dio});

  Options _mergeOptions(Options? options, {required JwtType jwt, ApiKeyType? apiKey, String? token, Map<String, String>? apiKeyMap}) {
    final Map<String, dynamic> extra = Map<String, dynamic>.from(options?.extra ?? {});

    extra[dioJwtExtraKey] = jwt;
    if (apiKey == null) {
      extra.remove(dioApiKeyExtraKey);
      extra.remove(dioApiKeyMapExtraKey);
    } else {
      extra[dioApiKeyExtraKey] = apiKey;
    }

    if (jwt == JwtType.special && token != null) {
      extra[dioTokenExtraKey] = token;
    } else {
      extra.remove(dioTokenExtraKey);
    }

    if (apiKey == ApiKeyType.special && apiKeyMap != null) {
      extra[dioApiKeyMapExtraKey] = apiKeyMap;
    } else {
      extra.remove(dioApiKeyMapExtraKey);
    }

    return (options ?? Options()).copyWith(extra: extra);
  }

  Future<Either<Failure, Response<T>>> _request<T>(Future<Response<T>> Function() requestCallable) async {
    try {
      final Response<T> response = await requestCallable();
      return Right(response);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  /// Result-based GET request for migrated features.
  Future<Either<Failure, Response<T>>> get<T>({required String url, Map<String, dynamic>? queryParameters, required JwtType jwt, ApiKeyType? apiKey, String? token, Map<String, String>? apiKeyMap, Options? options, CancelToken? cancelToken}) {
    return _request<T>(
      () => dio.get<T>(
        url,
        queryParameters: queryParameters,
        options: _mergeOptions(options, jwt: jwt, apiKey: apiKey, token: token, apiKeyMap: apiKeyMap),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based POST request for migrated features.
  Future<Either<Failure, Response<T>>> post<T>({required String url, dynamic data, Map<String, dynamic>? queryParameters, required JwtType jwt, ApiKeyType? apiKey, String? token, Map<String, String>? apiKeyMap, Options? options, CancelToken? cancelToken}) {
    return _request<T>(
      () => dio.post<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, jwt: jwt, apiKey: apiKey, token: token, apiKeyMap: apiKeyMap),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PUT request for migrated features.
  Future<Either<Failure, Response<T>>> put<T>({required String url, dynamic data, Map<String, dynamic>? queryParameters, required JwtType jwt, ApiKeyType? apiKey, String? token, Map<String, String>? apiKeyMap, Options? options, CancelToken? cancelToken}) {
    return _request<T>(
      () => dio.put<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, jwt: jwt, apiKey: apiKey, token: token, apiKeyMap: apiKeyMap),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PATCH request for migrated features.
  Future<Either<Failure, Response<T>>> patch<T>({required String url, dynamic data, Map<String, dynamic>? queryParameters, required JwtType jwt, ApiKeyType? apiKey, String? token, Map<String, String>? apiKeyMap, Options? options, CancelToken? cancelToken}) {
    return _request<T>(
      () => dio.patch<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, jwt: jwt, apiKey: apiKey, token: token, apiKeyMap: apiKeyMap),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based DELETE request for migrated features.
  Future<Either<Failure, Response<T>>> delete<T>({required String url, required JwtType jwt, ApiKeyType? apiKey, String? token, Map<String, String>? apiKeyMap, Options? options, CancelToken? cancelToken}) {
    return _request<T>(
      () => dio.delete<T>(
        url,
        options: _mergeOptions(options, jwt: jwt, apiKey: apiKey, token: token, apiKeyMap: apiKeyMap),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Opens a server-sent event request without buffering its response body.
  Future<Either<Failure, Response<ResponseBody>>> stream({required String url, Map<String, dynamic>? queryParameters, required JwtType jwt, ApiKeyType? apiKey, String? token, Map<String, String>? apiKeyMap, Options? options, CancelToken? cancelToken}) async {
    try {
      final Response<ResponseBody> response = await dio.get<ResponseBody>(
        url,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _mergeOptions(
          (options ?? Options()).copyWith(responseType: ResponseType.stream, receiveTimeout: Duration.zero),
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
}
