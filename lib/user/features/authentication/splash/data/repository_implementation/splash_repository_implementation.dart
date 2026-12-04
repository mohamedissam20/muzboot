import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/splash_repository_abstraction.dart';

class SplashRepositoryImplementation implements SplashRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  SplashRepositoryImplementation({required this.localDataSourceAbstraction});

  @override
  Either<Failure, bool> getOnboardingComplete() {
    return localDataSourceAbstraction.getOnboardingComplete();
  }
}
