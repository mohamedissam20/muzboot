import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/location_helper.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';

import 'data/data_source/remote/remote_data_source_abstraction.dart';
import 'data/data_source/remote/remote_data_source_implementation.dart';
import 'data/repository_implementation/google_maps_repo_implementation.dart';
import 'domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'domain/use_cases/get_place_name_use_case.dart';
import 'domain/use_cases/get_searched_places_use_case.dart';
import 'domain/use_cases/get_user_current_position_use_case.dart';
import 'domain/use_cases/set_user_location_use_case.dart';
import 'presentation/map/controller/google_maps_cubit.dart';
import 'presentation/search/controller/search_location_cubit.dart';

void registerGoogleMapsFeatureDependencies({
  required GetIt serviceLocator,
  RemoteDataSourceAbstraction? remoteDataSource,
  GoogleMapsRepoAbstraction? repositoryAbstraction,
}) {
  if (!serviceLocator.isRegistered<LocationHelper>()) {
    serviceLocator.registerLazySingleton<LocationHelper>(LocationHelper.new);
  }

  if (repositoryAbstraction != null) {
    serviceLocator.registerSingleton<GoogleMapsRepoAbstraction>(
      repositoryAbstraction,
    );
  } else {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () =>
          remoteDataSource ??
          RemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
            locationHelper: serviceLocator<LocationHelper>(),
          ),
    );
    serviceLocator.registerLazySingleton<GoogleMapsRepoAbstraction>(
      () => GoogleMapsRepoImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
        permissionHandler: serviceLocator<PermissionHandlerService>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<GetPlaceNameUseCase>(
    () => GetPlaceNameUseCase(
      repoAbstraction: serviceLocator<GoogleMapsRepoAbstraction>(),
    ),
  );
  serviceLocator.registerLazySingleton<GetSearchedPlacesUseCase>(
    () => GetSearchedPlacesUseCase(
      repoAbstraction: serviceLocator<GoogleMapsRepoAbstraction>(),
    ),
  );
  serviceLocator.registerLazySingleton<GetUserCurrentPositionUseCase>(
    () => GetUserCurrentPositionUseCase(
      repoAbstraction: serviceLocator<GoogleMapsRepoAbstraction>(),
    ),
  );
  serviceLocator.registerLazySingleton<UpdateUserLocationUseCase>(
    () => UpdateUserLocationUseCase(
      repoAbstraction: serviceLocator<GoogleMapsRepoAbstraction>(),
    ),
  );

  serviceLocator.registerFactoryParam<GoogleMapsCubit, bool, void>(
    (bool selectionOnly, _) => GoogleMapsCubit(
      getPlaceNameUseCase: serviceLocator<GetPlaceNameUseCase>(),
      getUserCurrentPositionUseCase:
          serviceLocator<GetUserCurrentPositionUseCase>(),
      updateUserLocationUseCase: serviceLocator<UpdateUserLocationUseCase>(),
      selectionOnly: selectionOnly,
    ),
  );
  serviceLocator.registerFactory<SearchLocationCubit>(
    () => SearchLocationCubit(
      getSearchedPlacesUseCase: serviceLocator<GetSearchedPlacesUseCase>(),
    ),
  );
}
