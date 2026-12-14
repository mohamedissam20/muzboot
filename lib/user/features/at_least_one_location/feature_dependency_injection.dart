import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/save_location_use_case.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/skip_location_use_case.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_database_service.dart';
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

  if (!serviceLocator
      .isRegistered<AtLeastOneLocationDraftRepositoryAbstraction>()) {
    serviceLocator
        .registerLazySingleton<AtLeastOneLocationDraftRepositoryAbstraction>(
          () => AtLeastOneLocationDraftRepositoryImplementation(
            localDataSourceAbstraction:
                serviceLocator<LocalDataSourceAbstraction>(),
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
            atLeastOneLocationDraftRepositoryAbstraction:
                serviceLocator<AtLeastOneLocationDraftRepositoryAbstraction>(),
          ),
    );
  }
}
