import 'dart:async';

import 'package:shopping/user/core/error/app_error.dart';
import 'timeout_failures.dart';

class TimeoutFailureMapper {
  const TimeoutFailureMapper._();

  /// Maps TimeoutException to appropriate timeout failure
  static AppError fromTimeoutException(TimeoutException e, StackTrace? st) {
    final msg = e.message?.toLowerCase() ?? '';

    if (msg.contains('socket') || msg.contains('network')) {
      return NetworkTimeoutFailure(
        operation: 'network',
        duration: e.duration,
        raw: e,
        stackTrace: st,
      );
    }
    if (msg.contains('database') || msg.contains('sql')) {
      return DatabaseTimeoutFailure(
        operation: 'database',
        duration: e.duration,
        raw: e,
        stackTrace: st,
      );
    }
    if (msg.contains('location') || msg.contains('gps')) {
      return LocationTimeoutFailure(raw: e, stackTrace: st);
    }

    return TimeoutFailure(
      message: 'Operation timed out',
      type: 'TIMEOUT',
      operation: null,
      duration: e.duration,
      raw: e,
      stackTrace: st,
      errorCategory: ErrorCategory.system,
    );
  }
}
