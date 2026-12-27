import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/location_failures/location_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/location_coordinates_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/map/controller/google_maps_states.dart';
import 'package:shopping/user/modules/application/features/google_maps/map_selection_boundary_presets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel toastChannel = MethodChannel(
    'PonnamKarthik/fluttertoast',
  );
  const inRange = LatLng(29.3152704076674, 30.852594673633572);

  setUpAll(() {
    ScreenUtil.configure(
      data: const MediaQueryData(size: Size(384, 805)),
      designSize: const Size(384, 805),
      splitScreenMode: false,
      minTextAdapt: false,
    );
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          toastChannel,
          (MethodCall call) async => true,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  test(
    'map applies an optional boundary and minimum zoom before reverse geocoding',
    () async {
      final repository = FakeGoogleMapsRepository();
      final cubit = createCubit(
        repository,
        selectionBoundary: MapSelectionBoundaryPresets.fayoumDeliveryArea,
      );
      addTearDown(cubit.close);

      cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 14.9));
      await cubit.onCameraIdle();
      expect(repository.reverseRequests, 0);
      expect(cubit.state.hintText, 'Zoom in to choose a precise location.');

      cubit.onCameraMove(
        const CameraPosition(target: LatLng(30, 31), zoom: 19),
      );
      await cubit.onCameraIdle();
      expect(repository.reverseRequests, 0);
      expect(cubit.state.hintText, 'Choose a location inside Fayoum.');
    },
  );

  test('a valid boundary includes points on its edge', () async {
    final MapSelectionBoundaryEntity boundary = MapSelectionBoundaryEntity(
      points: const [
        LocationCoordinatesEntity(latitude: 29, longitude: 30),
        LocationCoordinatesEntity(latitude: 30, longitude: 30),
        LocationCoordinatesEntity(latitude: 30, longitude: 31),
        LocationCoordinatesEntity(latitude: 29, longitude: 31),
      ],
    );
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
    final GoogleMapsCubit cubit = createCubit(
      repository,
      selectionBoundary: boundary,
    );
    addTearDown(cubit.close);

    cubit.onCameraMove(
      const CameraPosition(target: LatLng(29.5, 30), zoom: 17),
    );
    await cubit.onCameraIdle();

    expect(repository.reverseRequests, 1);
    expect(cubit.state.canSetLocation, isTrue);
    expect(cubit.state.hintText, 'Fayoum, Egypt');
  });

  test(
    'a polygon crossing the international date line contains nearby points',
    () async {
      final MapSelectionBoundaryEntity boundary = MapSelectionBoundaryEntity(
        points: const [
          LocationCoordinatesEntity(latitude: 10, longitude: 179),
          LocationCoordinatesEntity(latitude: 10, longitude: -179),
          LocationCoordinatesEntity(latitude: 12, longitude: -179),
          LocationCoordinatesEntity(latitude: 12, longitude: 179),
        ],
      );
      final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
      final GoogleMapsCubit cubit = createCubit(
        repository,
        selectionBoundary: boundary,
      );
      addTearDown(cubit.close);

      cubit.onCameraMove(
        const CameraPosition(target: LatLng(11, 180), zoom: 17),
      );
      await cubit.onCameraIdle();

      expect(repository.reverseRequests, 1);
      expect(cubit.state.canSetLocation, isTrue);
    },
  );

  test('an invalid boundary blocks reverse geocoding', () async {
    final MapSelectionBoundaryEntity boundary = MapSelectionBoundaryEntity(
      points: const [
        LocationCoordinatesEntity(latitude: 29, longitude: 30),
        LocationCoordinatesEntity(latitude: 30, longitude: 31),
      ],
    );
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
    final GoogleMapsCubit cubit = createCubit(
      repository,
      selectionBoundary: boundary,
    );
    addTearDown(cubit.close);

    cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17));
    await cubit.onCameraIdle();

    expect(repository.reverseRequests, 0);
    expect(cubit.state.canSetLocation, isFalse);
    expect(
      cubit.state.hintText,
      'The allowed area is not configured correctly.',
    );
  });

  test('a boundary with out-of-range coordinates is rejected', () async {
    final MapSelectionBoundaryEntity boundary = MapSelectionBoundaryEntity(
      points: const [
        LocationCoordinatesEntity(latitude: 91, longitude: 30),
        LocationCoordinatesEntity(latitude: 29, longitude: 31),
        LocationCoordinatesEntity(latitude: 30, longitude: 31),
      ],
    );
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
    final GoogleMapsCubit cubit = createCubit(
      repository,
      selectionBoundary: boundary,
    );
    addTearDown(cubit.close);

    cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17));
    await cubit.onCameraIdle();

    expect(repository.reverseRequests, 0);
    expect(cubit.state.canSetLocation, isFalse);
    expect(
      cubit.state.hintText,
      'The allowed area is not configured correctly.',
    );
  });

  test(
    'search results outside the optional boundary cannot be selected',
    () async {
      final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
      final GoogleMapsCubit cubit = createCubit(
        repository,
        selectionBoundary: MapSelectionBoundaryPresets.fayoumDeliveryArea,
      );
      addTearDown(cubit.close);

      cubit.handleBackFromSearch(
        const LocationLatLngAndDisplayNameEntity(
          lat: 30,
          lon: 31,
          displayName: 'Outside Fayoum',
        ),
      );

      expect(cubit.state.canSetLocation, isFalse);
      expect(cubit.state.hintText, 'Choose a location inside Fayoum.');
    },
  );

  test(
    'a newer camera position prevents a stale address replacing it',
    () async {
      final first = Completer<Either<Failure, String>>();
      final second = Completer<Either<Failure, String>>();
      final repository = FakeGoogleMapsRepository(
        reverseResponses: [first, second],
      );
      final cubit = createCubit(repository);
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

  test('reverse-geocoding errors can recover on a later camera idle', () async {
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
      reverseResult: const Left(
        UnknownFailure(message: 'Network unavailable.'),
      ),
    );
    final GoogleMapsCubit cubit = createCubit(repository);
    addTearDown(cubit.close);

    cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17));
    await cubit.onCameraIdle();
    expect(cubit.state.canSetLocation, isFalse);
    expect(cubit.state.hintText, 'Network unavailable.');

    repository.reverseResult = const Right('Recovered address');
    await cubit.onCameraIdle();

    expect(repository.reverseRequests, 2);
    expect(cubit.state.canSetLocation, isTrue);
    expect(cubit.state.hintText, 'Recovered address');
  });

  test('the latest current-location request wins', () async {
    final Completer<Either<Failure, LocationCoordinatesEntity>> firstResponse =
        Completer();
    final Completer<Either<Failure, LocationCoordinatesEntity>> secondResponse =
        Completer();
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
      currentPositionResponses: [firstResponse, secondResponse],
    );
    final GoogleMapsCubit cubit = createCubit(repository);
    addTearDown(cubit.close);

    final Future<void> firstRequest = cubit.getCurrentLocation();
    final Future<void> secondRequest = cubit.getCurrentLocation();
    secondResponse.complete(
      const Right(LocationCoordinatesEntity(latitude: 30.2, longitude: 31.3)),
    );
    await secondRequest;
    firstResponse.complete(
      const Right(LocationCoordinatesEntity(latitude: 29.3, longitude: 30.8)),
    );
    await firstRequest;

    expect(cubit.currentLocation, const LatLng(30.2, 31.3));
    expect(cubit.state.hintText, 'Finding your address…');
    expect(cubit.state.canSetLocation, isFalse);
  });

  test('location service disabled emits the enable-service state', () async {
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
      currentPositionResult: Left(
        LocationServiceDisabledFailure(
          rawError: StateError('location disabled'),
          stackTrace: StackTrace.current,
        ),
      ),
    );
    final GoogleMapsCubit cubit = createCubit(repository);
    addTearDown(cubit.close);

    await cubit.getCurrentLocation();

    expect(cubit.state, isA<ShowEnableLocationDialog>());
  });

  test(
    'closing the map cancels and ignores pending reverse geocoding',
    () async {
      final Completer<Either<Failure, String>> response = Completer();
      final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
        reverseResponses: [response],
      );
      final GoogleMapsCubit cubit = createCubit(repository);

      cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17));
      final Future<void> idleRequest = cubit.onCameraIdle();
      final CancelToken cancelToken =
          cubit.googleMapsHandler.reverseGeocodingCancelToken!;

      await cubit.close();
      expect(cancelToken.isCancelled, isTrue);

      response.complete(const Right('Late address'));
      await idleRequest;
    },
  );

  test(
    'remote updates disabled returns a selection without writing a profile',
    () async {
      final repository = FakeGoogleMapsRepository();
      final cubit = createCubit(repository, dontUpdateRemotely: true);
      addTearDown(cubit.close);

      cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17));
      await cubit.onCameraIdle();
      expect(cubit.state.hintText, 'Fayoum, Egypt');
      expect(cubit.state.canSetLocation, isTrue);

      final Future<GoogleMapsStates> selectedState = cubit.stream.first;
      await cubit.setLocation(
        locationLatLngAndDisplayNameEntity: LocationLatLngAndDisplayNameEntity(
          lat: inRange.latitude,
          lon: inRange.longitude,
          displayName: cubit.state.hintText,
        ),
      );
      final GoogleMapsStates selectedLocation = await selectedState;

      expect(repository.updateRequests, 0);
      expect(selectedLocation, isA<SetUserLocation>());
      expect((selectedLocation as SetUserLocation).userLocation, inRange);
    },
  );

  test('duplicate remote location updates only submit once', () async {
    final UserEntity? previousUser = AppConstants.user;
    AppConstants.user = const UserEntity(
      firstname: 'Test',
      lastname: 'User',
      phone: '000',
      email: 'test@example.invalid',
      lat: null,
      lng: null,
      id: 'user-1',
      writtenLocation: '',
      image: null,
      pin: null,
      countryKey: '+20',
      countryCode: 'EG',
    );
    addTearDown(() => AppConstants.user = previousUser);

    final Completer<Either<Failure, Unit>> updateResponse = Completer();
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
      updateResponse: updateResponse,
    );
    final GoogleMapsCubit cubit = createCubit(repository);
    addTearDown(cubit.close);
    cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17));
    await cubit.onCameraIdle();

    final LocationLatLngAndDisplayNameEntity location =
        LocationLatLngAndDisplayNameEntity(
          lat: inRange.latitude,
          lon: inRange.longitude,
          displayName: cubit.state.hintText,
        );
    final Future<void> firstUpdate = cubit.setLocation(
      locationLatLngAndDisplayNameEntity: location,
    );
    await cubit.setLocation(locationLatLngAndDisplayNameEntity: location);

    expect(repository.updateRequests, 1);
    expect(cubit.state.isSettingLocation, isTrue);

    updateResponse.complete(const Right(unit));
    await firstUpdate;

    expect(repository.updateRequests, 1);
    expect(AppConstants.user?.lat, inRange.latitude);
    expect(AppConstants.user?.lng, inRange.longitude);
    expect(AppConstants.user?.writtenLocation, 'Fayoum, Egypt');
    expect(cubit.state, isA<SetUserLocation>());
  });

  test(
    'a failed remote update can be retried without stale profile data',
    () async {
      final UserEntity? previousUser = AppConstants.user;
      AppConstants.user = const UserEntity(
        firstname: 'Test',
        lastname: 'User',
        phone: '000',
        email: 'test@example.invalid',
        lat: null,
        lng: null,
        id: 'user-1',
        writtenLocation: '',
        image: null,
        pin: null,
        countryKey: '+20',
        countryCode: 'EG',
      );
      addTearDown(() => AppConstants.user = previousUser);

      final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
        updateResults: [
          Left(UnknownFailure(message: 'Could not save this address.')),
          const Right(unit),
        ],
      );
      final GoogleMapsCubit cubit = createCubit(repository);
      addTearDown(cubit.close);
      cubit.onCameraMove(const CameraPosition(target: inRange, zoom: 17));
      await cubit.onCameraIdle();

      final LocationLatLngAndDisplayNameEntity location =
          LocationLatLngAndDisplayNameEntity(
            lat: inRange.latitude,
            lon: inRange.longitude,
            displayName: cubit.state.hintText,
          );
      await cubit.setLocation(locationLatLngAndDisplayNameEntity: location);

      expect(repository.updateRequests, 1);
      expect(cubit.state.isSettingLocation, isFalse);
      expect(AppConstants.user?.writtenLocation, '');
      expect(cubit.state, isNot(isA<SetUserLocation>()));

      await cubit.setLocation(locationLatLngAndDisplayNameEntity: location);

      expect(repository.updateRequests, 2);
      expect(cubit.state, isA<SetUserLocation>());
      expect(AppConstants.user?.writtenLocation, 'Fayoum, Egypt');
    },
  );

  test(
    'permanently denied location permission emits the matching state',
    () async {
      final repository = FakeGoogleMapsRepository(
        currentPositionResult: Left(
          LocationPermissionPermanentlyDeniedFailure(
            rawError: StateError('permanently denied'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
      final cubit = createCubit(repository);
      addTearDown(cubit.close);

      await cubit.getCurrentLocation();

      expect(cubit.state, isA<ShowPermissionDeniedDialog>());
      expect(
        (cubit.state as ShowPermissionDeniedDialog).permanentlyDenied,
        isTrue,
      );
    },
  );

  test(
    'retryable permission denial emits a non-permanent permission state',
    () async {
      final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
        currentPositionResult: Left(
          LocationPermissionFailure(
            rawError: StateError('permission denied'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
      final GoogleMapsCubit cubit = createCubit(repository);
      addTearDown(cubit.close);

      await cubit.getCurrentLocation();

      expect(cubit.state, isA<ShowPermissionDeniedDialog>());
      expect(
        (cubit.state as ShowPermissionDeniedDialog).permanentlyDenied,
        isFalse,
      );
    },
  );

  test('map type toggles in both directions', () async {
    final cubit = createCubit(FakeGoogleMapsRepository());
    addTearDown(cubit.close);

    cubit.toggleMapType();
    expect(cubit.state.mapType, MapType.hybrid);
    cubit.toggleMapType();
    expect(cubit.state.mapType, MapType.normal);
  });
}

GoogleMapsCubit createCubit(
  FakeGoogleMapsRepository repository, {
  bool dontUpdateRemotely = false,
  MapSelectionBoundaryEntity? selectionBoundary,
}) => GoogleMapsCubit(
  getPlaceNameUseCase: GetPlaceNameUseCase(repoAbstraction: repository),
  getUserCurrentPositionUseCase: GetUserCurrentPositionUseCase(
    repoAbstraction: repository,
  ),
  updateUserLocationUseCase: UpdateUserLocationUseCase(
    repoAbstraction: repository,
  ),
  dontUpdateRemotely: dontUpdateRemotely,
  selectionBoundary: selectionBoundary,
);

class FakeGoogleMapsRepository implements GoogleMapsRepoAbstraction {
  FakeGoogleMapsRepository({
    this.reverseResponses = const [],
    this.currentPositionResponses = const [],
    this.updateResponse,
    this.updateResults = const [],
    Either<Failure, String>? reverseResult,
    Either<Failure, LocationCoordinatesEntity>? currentPositionResult,
  }) : currentPositionResult =
           currentPositionResult ??
           Left(UnknownFailure(message: 'not configured')),
       reverseResult = reverseResult ?? const Right('Fayoum, Egypt');

  final List<Completer<Either<Failure, String>>> reverseResponses;
  final List<Completer<Either<Failure, LocationCoordinatesEntity>>>
  currentPositionResponses;
  final Completer<Either<Failure, Unit>>? updateResponse;
  final List<Either<Failure, Unit>> updateResults;
  final Either<Failure, LocationCoordinatesEntity> currentPositionResult;
  Either<Failure, String> reverseResult;
  int reverseRequests = 0;
  int currentPositionRequests = 0;
  int updateRequests = 0;

  @override
  Future<Either<Failure, String>> getPlaceName({
    required LocationCoordinatesEntity currentLocation,
    required CancelToken cancelToken,
  }) {
    final index = reverseRequests++;
    if (index < reverseResponses.length) return reverseResponses[index].future;
    return Future.value(reverseResult);
  }

  @override
  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async => const Right([]);

  @override
  Future<Either<Failure, LocationCoordinatesEntity>> getUserCurrentPosition() {
    final int requestIndex = currentPositionRequests++;
    if (requestIndex < currentPositionResponses.length) {
      return currentPositionResponses[requestIndex].future;
    }
    return Future.value(currentPositionResult);
  }

  @override
  Future<Either<Failure, Unit>> updateLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) {
    updateRequests++;
    if (updateResponse != null) return updateResponse!.future;
    if (updateRequests <= updateResults.length) {
      return Future.value(updateResults[updateRequests - 1]);
    }
    return Future.value(const Right(unit));
  }
}
