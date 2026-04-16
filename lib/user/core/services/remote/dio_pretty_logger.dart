import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioPrettyLogger {
  static Interceptor get interceptor {
    return PrettyDioLogger(
      request: true,
      requestHeader: true,
      requestBody: true,

      responseHeader: false,
      responseBody: true,

      error: true,

      compact: true,
      maxWidth: 120,

      enabled: _isLoggingEnabled,
      logPrint: _logPrint,
    );
  }

  /// تشغيل اللوج بس في debug
  static bool get _isLoggingEnabled => kDebugMode;

  /// Custom print (تقدر تربطه بأي logger system بعدين)
  static void _logPrint(Object object) {
    final message = object.toString();

    /// 🔒 إخفاء التوكنات أو البيانات الحساسة
    final sanitized = message
        .replaceAll(
          RegExp(r'Authorization: Bearer\s+\S+'),
          'Authorization: Bearer ***',
        )
        .replaceAll(RegExp(r'"token":\s*".*?"'), '"token": "***"');

    debugPrint(sanitized);
  }
}
