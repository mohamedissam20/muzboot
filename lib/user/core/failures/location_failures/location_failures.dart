import 'package:shopping/user/core/error/app_error.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Location / Maps Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all location and maps-related failures.
class LocationFailure extends AppError {
  const LocationFailure({
    required super.message,
    required super.type,
    super.code,
    super.raw,
    super.stackTrace,
    required super.errorCategory,
  });
}

/// The device's location service (GPS) is disabled.
class LocationServiceDisabledFailure extends LocationFailure {
  const LocationServiceDisabledFailure({
    super.message = 'Location service is disabled — please turn on GPS',
    super.type = 'LOCATION_SERVICE_DISABLED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

/// @deprecated — use [LocationServiceDisabledFailure] instead.
/// Kept for backward compatibility.
class LocationDisabledFailure extends LocationServiceDisabledFailure {
  const LocationDisabledFailure();
}
