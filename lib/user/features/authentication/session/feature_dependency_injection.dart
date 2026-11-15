import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/session/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/session/data/repository_implementation/session_repository_implementation.dart';
import 'package:shopping/user/features/authentication/session/domain/repository_abstraction/session_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session/domain/use_cases/persist_remember_me_preference_use_case.dart';

void registerSessionFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator.registerLazySingleton<LocalDataSourceAbstraction>(
    () => LocalDataSourceImplementation(
      secureStorageHelper: serviceLocator<SecureStorageHelper>(),
      cacheHelper: serviceLocator<CacheHelper>(),
    ),
  );

  serviceLocator.registerLazySingleton<SessionRepositoryAbstraction>(
    () => SessionRepositoryImplementation(
      localDataSourceAbstraction: serviceLocator<LocalDataSourceAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<PersistRememberMePreferenceUseCase>(
    () => PersistRememberMePreferenceUseCase(
      repositoryAbstraction: serviceLocator<SessionRepositoryAbstraction>(),
    ),
  );
}
