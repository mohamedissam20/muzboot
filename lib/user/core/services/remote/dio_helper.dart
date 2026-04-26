import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/error/app_error.dart';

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

  /// Result-based GET request for migrated features.
  Future<Either<AppError, Response<T>>> getAppError<T>({
    required String url,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _requestAppError<T>(
      () => dio.get<T>(
        url,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based POST request for migrated features.
  Future<Either<AppError, Response<T>>> postAppError<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _requestAppError<T>(
      () => dio.post<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PUT request for migrated features.
  Future<Either<AppError, Response<T>>> putAppError<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _requestAppError<T>(
      () => dio.put<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PATCH request for migrated features.
  Future<Either<AppError, Response<T>>> patchAppError<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _requestAppError<T>(
      () => dio.patch<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based DELETE request for migrated features.
  Future<Either<AppError, Response<T>>> deleteAppError<T>({
    required String url,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _requestAppError<T>(
      () => dio.delete<T>(
        url,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Either<AppError, Response<T>>> _requestAppError<T>(
    Future<Response<T>> Function() requestCallable,
  ) async {
    try {
      final response = await requestCallable();
      return Right(response);
    } on DioException catch (e, st) {
      return Left(_mapDioError(e, st));
    } catch (e, st) {
      return Left(
        AppError(
          message: e.toString(),
          type: 'UNKNOWN',
          raw: e,
          stackTrace: st,
        ),
      );
    }
  }

  AppError _mapDioError(DioException exception, StackTrace stackTrace) {

    final AppError appError = AppError(
      message: _extractMessage(exception),
      type: exception.type.name.toUpperCase(),
      code: exception.response?.statusCode,
      raw: exception,
      stackTrace: stackTrace,
    );

    print(appError.toString());

    return appError;
  }

  String _extractMessage(DioException exception) {
    final dynamic responseData = exception.response?.data;

    if (responseData is Map<String, dynamic>) {
      final dynamic rootMessage = responseData['message'];
      if (rootMessage is String && rootMessage.isNotEmpty) {
        return rootMessage;
      }

      final dynamic error = responseData['error'];
      if (error is Map<String, dynamic>) {
        final dynamic nestedMessage = error['message'];
        if (nestedMessage is String && nestedMessage.isNotEmpty) {
          return nestedMessage;
        }
      }
    }

    return exception.message ?? 'Unexpected network error';
  }
}
