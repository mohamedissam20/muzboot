import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_database_service.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/at_least_one_location/data/data.dart';
import 'package:shopping/user/features/at_least_one_location/domain/domain.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';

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
