import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_database_service.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'data/data_source/local/local_data_source_abstraction.dart';
import 'data/data_source/local/local_data_source_implementation.dart';
import 'data/data_source/remote/remote_data_source_abstraction.dart';
import 'data/data_source/remote/remote_data_source_implementation.dart';
import 'data/repository_implementation/at_least_one_location_repository_implementation.dart';
import 'domain/repository_abstraction/at_least_one_location_repository_abstraction.dart';
import 'domain/use_cases/get_selected_place_draft_use_case.dart';
import 'domain/use_cases/save_selected_place_draft_use_case.dart';
import 'domain/use_cases/save_location_use_case.dart';
import 'domain/use_cases/skip_location_use_case.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';

import 'presentation/controller/at_least_one_location_cubit.dart';

void registerAtLeastOneLocationFeatureDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<LocalDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<LocalDataSourceAbstraction>(
      () => LocalDataSourceImplementation(
        sqliteDatabaseService: serviceLocator<SQLiteDatabaseService>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<RemoteDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () => RemoteDataSourceImplementation(
        dioHelper: serviceLocator<DioHelper>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<AtLeastOneLocationRepositoryAbstraction>()) {
    serviceLocator
        .registerLazySingleton<AtLeastOneLocationRepositoryAbstraction>(
          () => AtLeastOneLocationRepositoryImplementation(
            localDataSourceAbstraction:
                serviceLocator<LocalDataSourceAbstraction>(),
            remoteDataSourceAbstraction:
                serviceLocator<RemoteDataSourceAbstraction>(),
          ),
        );
  }

  if (!serviceLocator.isRegistered<SaveLocationUseCase>()) {
    serviceLocator.registerLazySingleton<SaveLocationUseCase>(
      () => SaveLocationUseCase(
        atLeastOneLocationRepositoryAbstraction:
            serviceLocator<AtLeastOneLocationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SkipLocationUseCase>()) {
    serviceLocator.registerLazySingleton<SkipLocationUseCase>(
      () => SkipLocationUseCase(
        atLeastOneLocationRepositoryAbstraction:
            serviceLocator<AtLeastOneLocationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<GetSelectedPlaceDraftUseCase>()) {
    serviceLocator.registerLazySingleton<GetSelectedPlaceDraftUseCase>(
      () => GetSelectedPlaceDraftUseCase(
        atLeastOneLocationRepositoryAbstraction:
            serviceLocator<AtLeastOneLocationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SaveSelectedPlaceDraftUseCase>()) {
    serviceLocator.registerLazySingleton<SaveSelectedPlaceDraftUseCase>(
      () => SaveSelectedPlaceDraftUseCase(
        atLeastOneLocationRepositoryAbstraction:
            serviceLocator<AtLeastOneLocationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<AtLeastOneLocationCubit>()) {
    serviceLocator.registerFactoryParam<
      AtLeastOneLocationCubit,
      AuthenticationUserEntity,
      void
    >(
      (AuthenticationUserEntity authenticationUserEntity, _) =>
          AtLeastOneLocationCubit(
            authenticationUserEntity: authenticationUserEntity,
            saveLocationUseCase: serviceLocator<SaveLocationUseCase>(),
            skipLocationUseCase: serviceLocator<SkipLocationUseCase>(),
            getSelectedPlaceDraftUseCase:
                serviceLocator<GetSelectedPlaceDraftUseCase>(),
            saveSelectedPlaceDraftUseCase:
                serviceLocator<SaveSelectedPlaceDraftUseCase>(),
          ),
    );
  }
}
