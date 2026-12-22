import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/features/on_boarding/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/on_boarding/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/features/on_boarding/data/repository_implementation/on_boarding_repository_implementation.dart';
import 'package:shopping/user/features/on_boarding/domain/repository_abstraction/on_boarding_repository_abstraction.dart';
import 'package:shopping/user/features/on_boarding/domain/use_cases/complete_on_boarding_use_case.dart';
import 'package:shopping/user/features/on_boarding/presentation/controller/on_boarding_cubit.dart';

void registerOnBoardingFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<LocalDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<LocalDataSourceAbstraction>(
      () => LocalDataSourceImplementation(
        cacheHelper: serviceLocator<CacheHelper>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<OnBoardingRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<OnBoardingRepositoryAbstraction>(
      () => OnBoardingRepositoryImplementation(
        localDataSourceAbstraction:
            serviceLocator<LocalDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<CompleteOnBoardingUseCase>()) {
    serviceLocator.registerLazySingleton<CompleteOnBoardingUseCase>(
      () => CompleteOnBoardingUseCase(
        onBoardingRepositoryAbstraction:
            serviceLocator<OnBoardingRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<OnBoardingCubit>()) {
    serviceLocator.registerFactory<OnBoardingCubit>(
      () => OnBoardingCubit(
        completeOnBoardingUseCase: serviceLocator<CompleteOnBoardingUseCase>(),
      ),
    );
  }
}
