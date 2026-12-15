import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/user_profile/data/repository_implementation/user_profile_repository_implementation.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/get_user_profile_use_case.dart';

void registerUserProfileFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<RemoteDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () => RemoteDataSourceImplementation(
        dioHelper: serviceLocator<DioHelper>(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<UserProfileRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<UserProfileRepositoryAbstraction>(
      () => UserProfileRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<GetUserProfileUseCase>()) {
    serviceLocator.registerLazySingleton<GetUserProfileUseCase>(
      () => GetUserProfileUseCase(
        userProfileRepositoryAbstraction:
            serviceLocator<UserProfileRepositoryAbstraction>(),
      ),
    );
  }
}
