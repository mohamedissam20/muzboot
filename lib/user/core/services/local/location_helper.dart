import 'dart:async';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';

class LocationHelper {
  Future<Either<Failure, Position>> getCurrentUserLocation() async {
    try {
      final bool enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        final bool dialogResult = await Geolocator.openLocationSettings();
        if (!dialogResult) {
          throw LocationServiceDisabledException();
        }
      }
      final Position position = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 25));
      return Right(position);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
