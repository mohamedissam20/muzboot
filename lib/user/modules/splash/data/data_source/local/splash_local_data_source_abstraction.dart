import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class SplashLocalDataSourceAbstraction {
  Either<Failure, bool> getOnboardingComplete();

  Either<Failure, bool> getLoggedInPreference();

  Either<Failure, bool> getRememberMePreference();

  Future<Either<Failure, Unit>> clearActiveSession();
}
