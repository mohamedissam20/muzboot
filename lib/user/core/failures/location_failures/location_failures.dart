import 'package:shopping/user/core/failures/failure.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Location / Maps Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all location and maps-related failures.
class LocationFailure extends Failure {
  const LocationFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class LocationServiceDisabledFailure extends LocationFailure {
  const LocationServiceDisabledFailure({
    super.message = 'Location services are disabled.',
    required super.rawError,
    required super.stackTrace,
  });
}
