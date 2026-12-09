import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/on_boarding/domain/repository_abstraction/on_boarding_repository_abstraction.dart';

class CompleteOnBoardingUseCase {
  final OnBoardingRepositoryAbstraction onBoardingRepositoryAbstraction;

  CompleteOnBoardingUseCase({required this.onBoardingRepositoryAbstraction});

  Future<Either<Failure, Unit>> call() {
    return onBoardingRepositoryAbstraction.completeOnBoarding();
  }
}
