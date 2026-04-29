import 'dart:async';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';

class LocationHelper {
  final Future<Position> Function() getCurrentPosition;
  const LocationHelper({required this.getCurrentPosition});

  Future<Either<AppError, Position>> getCurrentUserLocation() async {
    try {
      final Position position = await getCurrentPosition();
      return Right(position);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
