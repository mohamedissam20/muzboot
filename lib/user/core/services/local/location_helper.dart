import 'dart:async';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';

class LocationHelper {
  final Future<Position> Function() getCurrentPosition;
  final Future<bool> Function() isLocationServiceEnabled;
  const LocationHelper({required this.getCurrentPosition, required this.isLocationServiceEnabled});

  Future<Either<Failure, Position>> getCurrentUserLocation() async {
    try {
      final bool enabled =
      await isLocationServiceEnabled();

      if (!enabled) {
        throw LocationServiceDisabledException();
      }
      final Position position = await getCurrentPosition();
      return Right(position);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
