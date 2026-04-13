import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/expired_token_interceptor.dart';
import 'package:shopping/shared/secure/secure_api_keys.dart';

class DioHelper {
  static const Duration _defaultTimeout = Duration(seconds: 20);
  static const String _refreshMarkerExtraKey = '__is_refresh_call__';

  final Dio dio;

  DioHelper._(this.dio);

  factory DioHelper.create({
    required void Function() onUnauthorizedLogout,
    Duration connectTimeout = _defaultTimeout,
    Duration sendTimeout = _defaultTimeout,
    Duration receiveTimeout = _defaultTimeout,
    bool receiveDataWhenStatusError = true,
  }) {
    final Dio dio = Dio(
      BaseOptions(
        receiveDataWhenStatusError: receiveDataWhenStatusError,
        sendTimeout: sendTimeout,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
      ),
    );

    dio.interceptors.add(
      ExpiredTokenInterceptor(dio, onUnauthorizedLogout),
    );

    return DioHelper._(dio);
  }

  /// Use this when you already created Dio elsewhere and only need helper APIs.
  factory DioHelper.from(Dio dio) => DioHelper._(dio);

  Map<String, dynamic> authHeaders({required String accessToken}) {
    return {'Authorization': 'Bearer $accessToken'};
  }

  Map<String, dynamic> supabaseServiceHeaders() {
    return {'Authorization': 'Bearer ${SecureApiKeys.supabaseKey}'};
  }

  Options buildOptions({
    String? accessToken,
    Map<String, dynamic>? headers,
    String? contentType,
    Map<String, dynamic>? extra,
    bool markAsRefreshCall = false,
    ResponseType? responseType,
    bool? followRedirects,
    ValidateStatus? validateStatus,
    bool? receiveDataWhenStatusError,
    Duration? sendTimeout,
    Duration? receiveTimeout,
  }) {
    final Map<String, dynamic> mergedHeaders = {
      if (accessToken != null) ...authHeaders(accessToken: accessToken),
      if (headers != null) ...headers,
    };

    final Map<String, dynamic> mergedExtra = {
      if (extra != null) ...extra,
      if (markAsRefreshCall) _refreshMarkerExtraKey: true,
    };

    return Options(
      headers: mergedHeaders.isEmpty ? null : mergedHeaders,
      contentType: contentType,
      extra: mergedExtra.isEmpty ? null : mergedExtra,
      responseType: responseType,
      followRedirects: followRedirects,
      validateStatus: validateStatus,
      receiveDataWhenStatusError: receiveDataWhenStatusError,
      sendTimeout: sendTimeout,
      receiveTimeout: receiveTimeout,
    );
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? data,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) {
    return dio.get<T>(
      path,
      queryParameters: queryParameters,
      data: data,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress ?? (received, total) {
        if (kDebugMode) {
          print("Downloading: ${(received / total * 100).toStringAsFixed(0)}%");
        }
      },
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress ?? (sent, total) {
        if (kDebugMode) {
          print("Uploading: ${(sent / total * 100).toStringAsFixed(0)}%");
        }
      },
      onReceiveProgress: onReceiveProgress ?? (received, total) {
        if (kDebugMode) {
          print("Downloading: ${(received / total * 100).toStringAsFixed(0)}%");
        }
      },
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress ?? (sent, total) {
        if (kDebugMode) {
          print("Uploading: ${(sent / total * 100).toStringAsFixed(0)}%");
        }
      },
      onReceiveProgress: onReceiveProgress ?? (received, total) {
        if (kDebugMode) {
          print("Downloading: ${(received / total * 100).toStringAsFixed(0)}%");
        }
      },
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> request<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return dio.request<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: options,
      onSendProgress: onSendProgress ?? (sent, total) {
        if (kDebugMode) {
          print("Uploading: ${(sent / total * 100).toStringAsFixed(0)}%");
        }
      },
      onReceiveProgress: onReceiveProgress ?? (received, total) {
        if (kDebugMode) {
          print("Downloading: ${(received / total * 100).toStringAsFixed(0)}%");
        }
      },
    );
  }

  /// Safe wrapper used by most helpers in this project pattern.
  /// Returns [Either<Failure, Response<T>>] instead of throwing.
  Future<Either<Failure, Response<T>>> safe<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      final Response<T> response = await request();
      return Right(response);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

