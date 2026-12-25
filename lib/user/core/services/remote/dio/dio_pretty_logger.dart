import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class DioPrettyLogger extends Interceptor {
  static bool get _isLoggingEnabled => kDebugMode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_isLoggingEnabled) {
      debugPrint('HTTP ${options.method} ${options.uri.host}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (_isLoggingEnabled) {
      debugPrint(
        'HTTP ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.uri.host}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_isLoggingEnabled) {
      debugPrint(
        'HTTP ${err.response?.statusCode ?? 'err'} '
        '${err.requestOptions.method} ${err.requestOptions.uri.host}',
      );
    }
    handler.next(err);
  }
}
