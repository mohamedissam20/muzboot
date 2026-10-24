import 'package:geolocator/geolocator.dart';

import '../failure.dart';
import 'location_failures.dart';

class LocationFailureMapper {
  const LocationFailureMapper._();

  static Failure fromLocationServiceDisabledException(
    LocationServiceDisabledException e, [
    StackTrace? st,
  ]) {
    return LocationServiceDisabledFailure(rawError: e, stackTrace: st);
  }
}
