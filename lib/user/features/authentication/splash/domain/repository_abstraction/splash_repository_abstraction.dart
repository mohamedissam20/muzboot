import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';

abstract class SplashRepositoryAbstraction {
  Future<Either<Failure, SplashResolutionEntity>> resolveStartup();
}
