import 'package:shopping/user/core/error/app_error.dart';

class TimeoutFailure extends AppError {
  final String? operation;
  final Duration? duration;

  const TimeoutFailure({
    this.operation,
    this.duration,
    required super.message,
    required super.type,
    super.code,
    required super.raw,
    super.stackTrace,
    required super.errorCategory,
  });

  @override
  List<Object?> get props => [
    message,
    type,
    code,
    operation,
    duration,
    raw,
    errorCategory,
  ];
}

class NetworkTimeoutFailure extends TimeoutFailure {
  const NetworkTimeoutFailure({
    required super.operation,
    required super.duration,
    super.message = 'Network request timed out',
    super.type = 'NETWORK_TIMEOUT',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class DatabaseTimeoutFailure extends TimeoutFailure {
  const DatabaseTimeoutFailure({
    required super.operation,
    required super.duration,
    super.message = 'Database operation timed out',
    super.type = 'DATABASE_TIMEOUT',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class LocationTimeoutFailure extends TimeoutFailure {
  const LocationTimeoutFailure({
    super.message = 'Location update timed out',
    super.type = 'LOCATION_TIMEOUT',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}
