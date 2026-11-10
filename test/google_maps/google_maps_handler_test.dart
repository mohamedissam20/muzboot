import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'package:shopping/user/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/user/features/google_maps/presentation/map/controller/google_maps_states.dart';

void main() {
  const inRange = LatLng(29.3152704076674, 30.852594673633572);

  test(
    'map requests a reverse geocode only when zoom and range allow it',
    () async {
      final repository = _FakeGoogleMapsRepository();
      final cubit = _cubit(repository);
      addTearDown(cubit.close);

      cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17.9));
      await cubit.onCameraIdle();
      expect(repository.reverseRequests, 0);
      expect(cubit.state.hintText, 'zoom in to detect your location');

      cubit.onCameraMove(
        const CameraPosition(target: LatLng(30, 31), zoom: 19),
      );
      await cubit.onCameraIdle();
      expect(repository.reverseRequests, 0);
      expect(cubit.state.hintText, 'out of our range');
    },
  );

  test(
    'a newer camera position prevents a stale address replacing it',
    () async {
      final first = Completer<Either<Failure, String>>();
      final second = Completer<Either<Failure, String>>();
      final repository = _FakeGoogleMapsRepository(
        reverseResponses: [first, second],
      );
      final cubit = _cubit(repository);
      addTearDown(cubit.close);

      cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 19));
      final firstIdle = cubit.onCameraIdle();
      expect(repository.reverseRequests, 1);

      cubit.onCameraMove(
        const CameraPosition(target: LatLng(29.316, 30.853), zoom: 19),
      );
      final secondIdle = cubit.onCameraIdle();
      expect(repository.reverseRequests, 2);

      second.complete(const Right('New address'));
      await secondIdle;
      first.complete(const Right('Old address'));
      await firstIdle;

      expect(cubit.state.hintText, 'New address');
      expect(cubit.state.canSetLocation, isTrue);
      expect(cubit.state.loadingPlaceName, isFalse);
    },
  );

  test(
    'selection-only mode returns a selection without writing a profile',
    () async {
      final repository = _FakeGoogleMapsRepository();
      final cubit = _cubit(repository, selectionOnly: true);
      addTearDown(cubit.close);
      final emitted = <GoogleMapsStates>[];
      final subscription = cubit.stream.listen(emitted.add);
      addTearDown(subscription.cancel);

      await cubit.setLocation(
        locationLatLngAndDisplayNameEntity: LocationLatLngAndDisplayNameEntity(
          lat: 29.3,
          lon: 30.8,
          displayName: 'Fayoum, Egypt',
        ),
      );

      expect(repository.updateRequests, 0);
      expect(emitted.single, isA<SetUserLocation>());
      expect(
        (emitted.single as SetUserLocation).userLocation,
        const LatLng(29.3, 30.8),
      );
    },
  );

  test(
    'permanently denied location permission emits the matching state',
    () async {
      final repository = _FakeGoogleMapsRepository(
        currentPositionResult: Left(
          LocationPermissionPermanentlyDeniedFailure(
            rawError: StateError('permanently denied'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
      final cubit = _cubit(repository);
      addTearDown(cubit.close);

      await cubit.getCurrentLocation();

      expect(cubit.state, isA<ShowPermissionDeniedDialog>());
      expect(
        (cubit.state as ShowPermissionDeniedDialog).permanentlyDenied,
        isTrue,
      );
    },
  );

  test('map type toggles in both directions', () async {
    final cubit = _cubit(_FakeGoogleMapsRepository());
    addTearDown(cubit.close);

    cubit.toggleMapType();
    expect(cubit.state.mapType, MapType.hybrid);
    cubit.toggleMapType();
    expect(cubit.state.mapType, MapType.normal);
  });
}

GoogleMapsCubit _cubit(
  _FakeGoogleMapsRepository repository, {
  bool selectionOnly = false,
}) => GoogleMapsCubit(
  getPlaceNameUseCase: GetPlaceNameUseCase(repoAbstraction: repository),
  getUserCurrentPositionUseCase: GetUserCurrentPositionUseCase(
    repoAbstraction: repository,
  ),
  updateUserLocationUseCase: UpdateUserLocationUseCase(
    repoAbstraction: repository,
  ),
  selectionOnly: selectionOnly,
);

class _FakeGoogleMapsRepository implements GoogleMapsRepoAbstraction {
  _FakeGoogleMapsRepository({
    this.reverseResponses = const [],
    Either<Failure, Position>? currentPositionResult,
  }) : currentPositionResult =
           currentPositionResult ??
           Left(UnknownFailure(message: 'not configured'));

  final List<Completer<Either<Failure, String>>> reverseResponses;
  final Either<Failure, Position> currentPositionResult;
  int reverseRequests = 0;
  int updateRequests = 0;

  @override
  Future<Either<Failure, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) {
    final index = reverseRequests++;
    if (index < reverseResponses.length) return reverseResponses[index].future;
    return Future.value(const Right('Fayoum, Egypt'));
  }

  @override
  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async => const Right([]);

  @override
  Future<Either<Failure, Position>> getUserCurrentPosition() async =>
      currentPositionResult;

  @override
  Future<Either<Failure, Unit>> updateLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    updateRequests++;
    return const Right(unit);
  }
}
