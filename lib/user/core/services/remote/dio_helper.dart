import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';

/// A robust wrapper around [Dio] that centralizes error handling,
/// token injection, and response mapping across the entire application.

abstract class AccessTokenType {}

class UserAccessToken extends AccessTokenType {}

class SpecialAccessToken extends AccessTokenType {
  final String token;
  SpecialAccessToken(this.token);
}

class NoAccessToken extends AccessTokenType {}

class DioHelper {
  final Dio dio;

  const DioHelper({required this.dio});

  /// Performs a GET request.
  Future<Either<Failure, Response<T>>> get<T>({
    required String url,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.get<T>(
        url,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a POST request.
  Future<Either<Failure, Response<T>>> post<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.post<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a PUT request.
  Future<Either<Failure, Response<T>>> put<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.put<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a PATCH request.
  Future<Either<Failure, Response<T>>> patch<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.patch<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a DELETE request.
  Future<Either<Failure, Response<T>>> delete<T>({
    required String url,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.delete<T>(
        url,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Downloads a file to the system.
  Future<Either<Failure, Response>> download({
    required String url,
    required dynamic savePath,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
    void Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final response = await dio.download(
        url,
        savePath,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
        onReceiveProgress:
            onReceiveProgress ??
            (received, total) {
              if (kDebugMode && total > 0) {
                if (kDebugMode) {
                  print(
                    "Downloading: ${(received / total * 100).toStringAsFixed(0)}%",
                  );
                }
              }
            },
      );
      return Right(response);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  /// Safely merges standard [Options] with the Authorization header
  /// if an access token is provided.
  Options? _mergeOptions(Options? options, AccessTokenType accessToken) {
    final String? bearerToken = accessToken is UserAccessToken
        ? AppConstants.accessToken
        : accessToken is SpecialAccessToken
        ? accessToken.token
        : null;

    final Map<String, dynamic> newHeaders = Map<String, dynamic>.from(
      options?.headers ?? {},
    );

    if (bearerToken != null) {
      newHeaders["Authorization"] = 'Bearer $bearerToken';
    }

    return (options ?? Options()).copyWith(headers: newHeaders);
  }

  /// A central method that executes all API calls and safely maps any
  /// thrown Exception/Error into an app-specific [Failure].
  Future<Either<Failure, Response<T>>> _request<T>(
    Future<Response<T>> Function() requestCallable,
  ) async {
    try {
      final response = await requestCallable();
      return Right(response);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
