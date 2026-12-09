import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, Unit>> completeOnBoarding();
}
