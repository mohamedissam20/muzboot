import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

abstract class GetUserCurrentPositionRepoAbstraction {
  Future<Either<Failure, Position>> getUserCurrentPosition();
}
