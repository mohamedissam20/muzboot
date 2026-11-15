import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/data/repository_implementation/session_management_repository_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/logout_session_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/persist_authenticated_session_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/refresh_session_use_case.dart';

void registerSessionManagementFeatureDependencies({
  required GetIt serviceLocator,
  LocalDataSourceAbstraction? localDataSource,
  RemoteDataSourceAbstraction? remoteDataSource,
  SessionManagementRepositoryAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator.registerSingleton<SessionManagementRepositoryAbstraction>(
      repositoryAbstraction,
    );
  } else {
    serviceLocator.registerLazySingleton<LocalDataSourceAbstraction>(
      () =>
          localDataSource ??
          LocalDataSourceImplementation(
            secureStorageHelper: serviceLocator<SecureStorageHelper>(),
            cacheHelper: serviceLocator<CacheHelper>(),
          ),
    );

    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () =>
          remoteDataSource ??
          RemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
          ),
    );

    serviceLocator
        .registerLazySingleton<SessionManagementRepositoryAbstraction>(
          () => SessionManagementRepositoryImplementation(
            localDataSourceAbstraction:
                serviceLocator<LocalDataSourceAbstraction>(),
            remoteDataSourceAbstraction:
                serviceLocator<RemoteDataSourceAbstraction>(),
          ),
        );
  }

  serviceLocator.registerLazySingleton<PersistAuthenticatedSessionUseCase>(
    () => PersistAuthenticatedSessionUseCase(
      repositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RefreshSessionUseCase>(
    () => RefreshSessionUseCase(
      repositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<LogoutSessionUseCase>(
    () => LogoutSessionUseCase(
      repositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );
}
