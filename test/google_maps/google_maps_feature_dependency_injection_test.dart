import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/user/features/google_maps/feature_dependency_injection.dart';
import 'package:shopping/user/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/user/features/google_maps/presentation/search/controller/search_location_cubit.dart';

void main() {
  test(
    'feature DI resolves both cubits using only the injected fake repository',
    () async {
      final locator = GetIt.asNewInstance();
      final repository = _FakeGoogleMapsRepository();
      registerGoogleMapsFeatureDependencies(
        serviceLocator: locator,
        repositoryAbstraction: repository,
      );

      final selectionCubit = locator<GoogleMapsCubit>(param1: true);
      final updateCubit = locator<GoogleMapsCubit>(param1: false);
      final searchCubit = locator<SearchLocationCubit>();
      addTearDown(() async {
        await selectionCubit.close();
        await updateCubit.close();
        await searchCubit.close();
        await locator.reset();
      });

      expect(selectionCubit.selectionOnly, isTrue);
      expect(updateCubit.selectionOnly, isFalse);
      expect(locator<GoogleMapsRepoAbstraction>(), same(repository));
    },
  );
}

class _FakeGoogleMapsRepository implements GoogleMapsRepoAbstraction {
  @override
  Future<Either<Failure, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async => const Right('Fake place');

  @override
  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async => const Right([]);

  @override
  Future<Either<Failure, Position>> getUserCurrentPosition() async =>
      Left(UnknownFailure(message: 'not configured'));

  @override
  Future<Either<Failure, Unit>> updateLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async => const Right(unit);
}
