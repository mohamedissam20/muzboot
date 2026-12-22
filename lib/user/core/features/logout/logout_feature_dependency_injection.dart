import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/logout/data/data_source/remote/logout_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/logout/data/data_source/remote/logout_remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/logout/data/repository_implementation/logout_repository_implementation.dart';
import 'package:shopping/user/core/features/logout/domain/repository_abstraction/logout_repository_abstraction.dart';
import 'package:shopping/user/core/features/logout/domain/use_cases/logout_use_case.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';

void registerLogoutFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<LogoutRemoteDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<LogoutRemoteDataSourceAbstraction>(
      () => LogoutRemoteDataSourceImplementation(
        dioHelper: serviceLocator<DioHelper>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<LogoutRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<LogoutRepositoryAbstraction>(
      () => LogoutRepositoryImplementation(
        cacheHelper: serviceLocator<CacheHelper>(),
        secureStorageHelper: serviceLocator<SecureStorageHelper>(),
        logoutRemoteDataSourceAbstraction:
            serviceLocator<LogoutRemoteDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<LogoutUseCase>()) {
    serviceLocator.registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(
        logoutRepositoryAbstraction:
            serviceLocator<LogoutRepositoryAbstraction>(),
      ),
    );
  }
}
