import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Timeout Failure
// ─────────────────────────────────────────────────────────────────────────────

/// A generic timeout — use more specific subclasses when possible.
class TimeoutFailure extends Failure {
  /// The name of the operation that timed out (e.g. 'login', 'fetch_products').
  final String? operation;

  /// How long was waited before the timeout (optional, for diagnostics).
  final Duration? duration;

  const TimeoutFailure(
    super.message, {
    this.operation,
    this.duration,
    super.originalException,
    super.stackTrace,
  }) : super(code: 'TIMEOUT');

  @override
  List<Object?> get props => [...super.props, operation, duration];

  @override
  String get displayMessage =>
      operation != null ? 'Operation "$operation" timed out' : message;
}

/// The HTTP/network request was not completed in time.
class NetworkTimeoutFailure extends TimeoutFailure {
  const NetworkTimeoutFailure({Duration? duration})
    : super('Network request timed out', duration: duration);
}

/// A database operation exceeded its allowed time.
class DatabaseTimeoutFailure extends TimeoutFailure {
  const DatabaseTimeoutFailure({Duration? duration})
    : super('Database operation timed out', duration: duration);
}
