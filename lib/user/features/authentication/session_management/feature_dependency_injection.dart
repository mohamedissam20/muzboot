import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/data/repository_implementation/session_management_repository_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/logout_session_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/clear_invalid_session_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/get_session_status_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/persist_authenticated_session_use_case.dart';

void registerSessionManagementFeatureDependencies({
  required GetIt serviceLocator,
  LocalDataSourceAbstraction? localDataSource,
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
            cacheHelper: serviceLocator<CacheHelper>(),
            secureStorageHelper: serviceLocator<SecureStorageHelper>(),
          ),
    );

    serviceLocator
        .registerLazySingleton<SessionManagementRepositoryAbstraction>(
          () => SessionManagementRepositoryImplementation(
            localDataSourceAbstraction:
                serviceLocator<LocalDataSourceAbstraction>(),
          ),
        );
  }

  serviceLocator.registerLazySingleton<ActivateSavedAccountUseCase>(
    () => ActivateSavedAccountUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RemoveSavedAccountUseCase>(
    () => RemoveSavedAccountUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<ClearInvalidSessionUseCase>(
    () => ClearInvalidSessionUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<LogoutSessionUseCase>(
    () => LogoutSessionUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<PersistAuthenticatedSessionUseCase>(
    () => PersistAuthenticatedSessionUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<GetSessionStatusUseCase>(
    () => GetSessionStatusUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );
}
