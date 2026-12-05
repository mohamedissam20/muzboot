import 'dart:async';

import '../failure.dart';
import 'timeout_failures.dart';

class TimeoutFailureMapper {
  static Failure fromTimeoutException(
    TimeoutException error, [
    StackTrace? stackTrace,
  ]) {
    final String? message = error.message?.trim();
    return TimeoutFailure(
      message: message == null || message.isEmpty
          ? 'Operation timed out'
          : message,
      duration: error.duration,
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
