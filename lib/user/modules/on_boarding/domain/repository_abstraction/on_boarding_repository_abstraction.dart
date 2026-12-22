import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class OnBoardingRepositoryAbstraction {
  Future<Either<Failure, Unit>> completeOnBoarding();
}
