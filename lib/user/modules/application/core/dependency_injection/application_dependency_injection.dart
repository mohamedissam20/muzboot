import 'package:get_it/get_it.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/modules/application/features/basic_info/feature_dependency_injection.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/feature_dependency_injection.dart';
import 'package:shopping/user/modules/application/features/google_maps/feature_dependency_injection.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/session_expiration_event_channel.dart';
import 'package:shopping/user/modules/application/core/controller/application_cubit.dart';
import 'package:shopping/user/modules/application/features/home_layout/feature_dependency_injection.dart';
import 'package:shopping/user/modules/application/data/data_source/local/application_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/data/data_source/local/application_local_data_source_implementation.dart';
import 'package:shopping/user/modules/application/data/data_source/remote/application_remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/data/data_source/remote/application_remote_data_source_implementation.dart';
import 'package:shopping/user/modules/application/data/repository_implementation/application_repository_implementation.dart';
import 'package:shopping/user/modules/application/domain/repository_abstraction/application_repository_abstraction.dart';
import 'package:shopping/user/modules/application/domain/use_cases/get_application_user_profile_use_case.dart';
import 'package:shopping/user/modules/application/domain/use_cases/logout_use_case.dart';

void registerApplicationDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<ApplicationLocalDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<ApplicationLocalDataSourceAbstraction>(
      () => ApplicationLocalDataSourceImplementation(
        cacheHelper: serviceLocator<CacheHelper>(),
        secureStorageHelper: serviceLocator<SecureStorageHelper>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<ApplicationRemoteDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<ApplicationRemoteDataSourceAbstraction>(
          () => ApplicationRemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
          ),
        );
  }

  if (!serviceLocator.isRegistered<ApplicationRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<ApplicationRepositoryAbstraction>(
      () => ApplicationRepositoryImplementation(
        applicationLocalDataSourceAbstraction:
            serviceLocator<ApplicationLocalDataSourceAbstraction>(),
        applicationRemoteDataSourceAbstraction:
            serviceLocator<ApplicationRemoteDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<LogoutUseCase>()) {
    serviceLocator.registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(
        applicationRepositoryAbstraction:
            serviceLocator<ApplicationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<GetApplicationUserProfileUseCase>()) {
    serviceLocator.registerLazySingleton<GetApplicationUserProfileUseCase>(
      () => GetApplicationUserProfileUseCase(
        applicationRepositoryAbstraction:
            serviceLocator<ApplicationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<ApplicationCubit>()) {
    serviceLocator
        .registerFactoryParam<ApplicationCubit, ApplicationEntry, void>(
          (applicationEntry, _) => ApplicationCubit(
            logoutUseCase: serviceLocator<LogoutUseCase>(),
            getApplicationUserProfileUseCase:
                serviceLocator<GetApplicationUserProfileUseCase>(),
            sessionExpirationEventChannel:
                serviceLocator<SessionExpirationEventChannel>(),
            refreshCurrentSessionUseCase:
                serviceLocator<RefreshCurrentSessionUseCase>(),
            applicationEntry: applicationEntry,
          ),
        );
  }

  registerHomeLayoutFeatureDependencies(serviceLocator: serviceLocator);
  registerBasicInfoFeatureDependencies(serviceLocator: serviceLocator);
  registerAtLeastOneLocationFeatureDependencies(serviceLocator: serviceLocator);
  registerGoogleMapsFeatureDependencies(serviceLocator: serviceLocator);
}
