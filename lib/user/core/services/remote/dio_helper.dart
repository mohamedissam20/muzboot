import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/dio_inspector.dart';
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
      ExpiredTokenInspector(dio, onUnauthorizedLogout),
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

  Future<Response<T>> get<T>({
    required String url,
    String? accessToken,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    Options? options,
  }) {
    return dio.get<T>(
      url,
      queryParameters: queryParameters,
      options: options ?? buildOptions(accessToken: accessToken, headers: headers),
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> post<T>({
    required String url,
    dynamic data,
    String? accessToken,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    String? contentType,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    Options? options,
    bool markAsRefreshCall = false,
  }) {
    return dio.post<T>(
      url,
      data: data,
      queryParameters: queryParameters,
      options:
          options ??
          buildOptions(
            accessToken: accessToken,
            headers: headers,
            contentType: contentType,
            markAsRefreshCall: markAsRefreshCall,
          ),
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response<T>> patch<T>({
    required String url,
    dynamic data,
    String? accessToken,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    String? contentType,
    CancelToken? cancelToken,
    Options? options,
  }) {
    return dio.patch<T>(
      url,
      data: data,
      queryParameters: queryParameters,
      options:
          options ??
          buildOptions(
            accessToken: accessToken,
            headers: headers,
            contentType: contentType,
          ),
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> delete<T>({
    required String url,
    dynamic data,
    String? accessToken,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    String? contentType,
    CancelToken? cancelToken,
    Options? options,
  }) {
    return dio.delete<T>(
      url,
      data: data,
      queryParameters: queryParameters,
      options:
          options ??
          buildOptions(
            accessToken: accessToken,
            headers: headers,
            contentType: contentType,
          ),
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> request<T>({
    required String url,
    required String method,
    dynamic data,
    String? accessToken,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    String? contentType,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    Options? options,
  }) {
    final Options requestOptions =
        options ??
        buildOptions(
          accessToken: accessToken,
          headers: headers,
          contentType: contentType,
        ).copyWith(method: method);

    return dio.request<T>(
      url,
      data: data,
      queryParameters: queryParameters,
      options: requestOptions,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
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

