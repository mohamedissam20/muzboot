import 'dart:async';
import 'package:shopping/user/core/failures/permission_failure_mapper.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

class LocationHelper {
  final Future<Position> Function() getCurrentPosition;
  const LocationHelper({required this.getCurrentPosition});

  Future<Either<Failure, Position>> getCurrentUserLocation() async {
    try {
      final Position position = await getCurrentPosition();
      return Right(position);
    } on PermissionDeniedException {
      return Left(LocationPermissionFailure());
    } on LocationServiceDisabledException {
      return Left(LocationDisabledFailure());
    } on TimeoutException {
      return Left(UnknownFailure("Getting location timed out"));
    } on PlatformException catch (e) {
      return Left(UnknownFailure("Platform error: ${e.message}"));
    } catch (e) {
      return Left(UnknownFailure("Unexpected error: $e"));
    }
  }
}
