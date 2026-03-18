import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Location / Maps Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all location and mapping failures.
class LocationFailure extends Failure {
  const LocationFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// The device location service (GPS) is turned off.
class LocationServiceDisabledFailure extends LocationFailure {
  const LocationServiceDisabledFailure([
    super.message = 'Location service is disabled — please turn on GPS',
  ]) : super(code: 'LOCATION_SERVICE_DISABLED');
}

/// GPS hardware is not available on this device.
class GpsUnavailableFailure extends LocationFailure {
  const GpsUnavailableFailure([
    super.message = 'GPS is not available on this device',
  ]) : super(code: 'GPS_UNAVAILABLE');
}

/// Forward/reverse geocoding (address ↔ coordinates conversion) failed.
class GeocodingFailure extends LocationFailure {
  const GeocodingFailure([super.message = 'Geocoding failed'])
    : super(code: 'GEOCODING');
}

/// The location accuracy is insufficient for the operation (e.g. needs high accuracy).
class LocationAccuracyInsufficientFailure extends LocationFailure {
  const LocationAccuracyInsufficientFailure([
    super.message = 'Location accuracy is insufficient',
  ]) : super(code: 'LOCATION_ACCURACY');
}

/// A geofencing operation (register/monitor region) failed.
class GeofencingFailure extends LocationFailure {
  const GeofencingFailure([super.message = 'Geofencing operation failed'])
    : super(code: 'GEOFENCING');
}

/// The map could not be loaded or rendered.
class MapLoadFailure extends LocationFailure {
  const MapLoadFailure([super.message = 'Failed to load map'])
    : super(code: 'MAP_LOAD');
}

/// The route or directions could not be calculated.
class RouteCalculationFailure extends LocationFailure {
  const RouteCalculationFailure([super.message = 'Route calculation failed'])
    : super(code: 'ROUTE_CALCULATION');
}

/// Real-time location updates timed out.
class LocationTimeoutFailure extends LocationFailure {
  const LocationTimeoutFailure([super.message = 'Location update timed out'])
    : super(code: 'LOCATION_TIMEOUT');
}
