import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/local/refresh_token_local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/local/refresh_token_local_data_source_implementation.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/remote/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/remote/refresh_token_remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/refresh_token/data/repository_implementation/refresh_token_repository_implementation.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';

void registerRefreshTokenFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<RefreshTokenLocalDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<RefreshTokenLocalDataSourceAbstraction>(
          () => RefreshTokenLocalDataSourceImplementation(
            secureStorageHelper: serviceLocator<SecureStorageHelper>(),
          ),
        );
  }

  if (!serviceLocator.isRegistered<RefreshTokenRemoteDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<RefreshTokenRemoteDataSourceAbstraction>(
          () => RefreshTokenRemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
          ),
        );
  }

  if (!serviceLocator.isRegistered<RefreshTokenRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<RefreshTokenRepositoryAbstraction>(
      () => RefreshTokenRepositoryImplementation(
        cacheHelper: serviceLocator<CacheHelper>(),
        secureStorageHelper: serviceLocator<SecureStorageHelper>(),
        refreshTokenLocalDataSourceAbstraction:
            serviceLocator<RefreshTokenLocalDataSourceAbstraction>(),
        refreshTokenRemoteDataSourceAbstraction:
            serviceLocator<RefreshTokenRemoteDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<RefreshCurrentSessionUseCase>()) {
    serviceLocator.registerLazySingleton<RefreshCurrentSessionUseCase>(
      () => RefreshCurrentSessionUseCase(
        refreshTokenRepositoryAbstraction:
            serviceLocator<RefreshTokenRepositoryAbstraction>(),
      ),
    );
  }
}
