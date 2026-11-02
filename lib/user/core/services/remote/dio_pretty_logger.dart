import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class DioPrettyLogger {
  static Interceptor get interceptor {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_isLoggingEnabled) {
          debugPrint('HTTP ${options.method} ${options.uri.host}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        if (_isLoggingEnabled) {
          debugPrint(
            'HTTP ${response.statusCode} ${response.requestOptions.method} '
            '${response.requestOptions.uri.host}',
          );
        }
        handler.next(response);
      },
      onError: (error, handler) {
        if (_isLoggingEnabled) {
          debugPrint(
            'HTTP ${error.response?.statusCode ?? 'error'} '
            '${error.requestOptions.method} ${error.requestOptions.uri.host}',
          );
        }
        handler.next(error);
      },
    );
  }

  static bool get _isLoggingEnabled => kDebugMode;
}
