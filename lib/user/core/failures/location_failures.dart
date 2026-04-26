import 'package:shopping/user/core/error/app_error.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Location / Maps Failures
// ─────────────────────────────────────────────────────────────────────────────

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

class LocationServiceDisabledFailure extends LocationFailure {
  const LocationServiceDisabledFailure({
    super.message = 'Location service is disabled - please turn on GPS',
    super.type = 'LOCATION_SERVICE_DISABLED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class GpsUnavailableFailure extends LocationFailure {
  const GpsUnavailableFailure({
    super.message = 'GPS is not available on this device',
    super.type = 'GPS_UNAVAILABLE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class GeocodingFailure extends LocationFailure {
  const GeocodingFailure({
    super.message = 'Geocoding failed',
    super.type = 'GEOCODING',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class LocationAccuracyInsufficientFailure extends LocationFailure {
  const LocationAccuracyInsufficientFailure({
    super.message = 'Location accuracy is insufficient',
    super.type = 'LOCATION_ACCURACY',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class GeofencingFailure extends LocationFailure {
  const GeofencingFailure({
    super.message = 'Geofencing operation failed',
    super.type = 'GEOFENCING',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class MapLoadFailure extends LocationFailure {
  const MapLoadFailure({
    super.message = 'Failed to load map',
    super.type = 'MAP_LOAD',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class RouteCalculationFailure extends LocationFailure {
  const RouteCalculationFailure({
    super.message = 'Route calculation failed',
    super.type = 'ROUTE_CALCULATION',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class LocationTimeoutFailure extends LocationFailure {
  const LocationTimeoutFailure({
    super.message = 'Location update timed out',
    super.type = 'LOCATION_TIMEOUT',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}
