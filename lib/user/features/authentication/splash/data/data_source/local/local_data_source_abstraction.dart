import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
  Either<Failure, bool> getOnboardingComplete();

  Either<Failure, bool> getLoggedInSession();

  Either<Failure, bool> getRememberMePreference();
}
