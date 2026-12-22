import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/splash/data/data_source/local/splash_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/splash/domain/repository_abstraction/splash_repository_abstraction.dart';

class SplashRepositoryImplementation implements SplashRepositoryAbstraction {
  final SplashLocalDataSourceAbstraction splashLocalDataSourceAbstraction;

  const SplashRepositoryImplementation({
    required this.splashLocalDataSourceAbstraction,
  });

  @override
  Either<Failure, bool> getOnboardingComplete() {
    return splashLocalDataSourceAbstraction.getOnboardingComplete();
  }

  @override
  Either<Failure, bool> getLoggedInPreference() {
    return splashLocalDataSourceAbstraction.getLoggedInPreference();
  }

  @override
  Either<Failure, bool> getRememberMePreference() {
    return splashLocalDataSourceAbstraction.getRememberMePreference();
  }

  @override
  Future<Either<Failure, Unit>> clearActiveSession() {
    return splashLocalDataSourceAbstraction.clearActiveSession();
  }
}
