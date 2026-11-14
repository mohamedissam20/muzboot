import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/splash_repository_abstraction.dart';

class GetSplashResolutionUseCase {
  final SplashRepositoryAbstraction repositoryAbstraction;

  GetSplashResolutionUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, SplashResolutionEntity>> call() {
    return repositoryAbstraction.resolveStartup();
  }
}
