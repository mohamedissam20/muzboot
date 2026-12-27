import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, Unit>> requestLocationPermission();

  Future<Either<Failure, Position>> getCurrentPosition();
}
