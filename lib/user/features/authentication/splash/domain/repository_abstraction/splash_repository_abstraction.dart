import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class SplashRepositoryAbstraction {
  Either<Failure, bool> getOnboardingComplete();
}
