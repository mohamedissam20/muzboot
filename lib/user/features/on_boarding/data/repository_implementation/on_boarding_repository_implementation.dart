import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/on_boarding/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/on_boarding/domain/repository_abstraction/on_boarding_repository_abstraction.dart';

class OnBoardingRepositoryImplementation
    implements OnBoardingRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  OnBoardingRepositoryImplementation({
    required this.localDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> completeOnBoarding() {
    return localDataSourceAbstraction.completeOnBoarding();
  }
}
