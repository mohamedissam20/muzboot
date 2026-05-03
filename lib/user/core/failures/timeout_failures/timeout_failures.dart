import 'package:shopping/user/core/failures/failure.dart';

class TimeoutFailure extends Failure {
  final String? operation;
  final Duration? duration;

  const TimeoutFailure({
    this.operation,
    this.duration,
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });

  @override
  List<Object?> get props => [
    message,
    operation,
    duration,
    rawError,
    stackTrace,
  ];
}

class NetworkTimeoutFailure extends TimeoutFailure {
  const NetworkTimeoutFailure({
    required super.operation,
    required super.duration,
    super.message = 'Network request timed out',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseTimeoutFailure extends TimeoutFailure {
  const DatabaseTimeoutFailure({
    required super.operation,
    required super.duration,
    super.message = 'Database operation timed out',
    required super.rawError,
    required super.stackTrace,
  });
}

class LocationTimeoutFailure extends TimeoutFailure {
  const LocationTimeoutFailure({
    super.message = 'Location update timed out',
    required super.rawError,
    required super.stackTrace,
  });
}
