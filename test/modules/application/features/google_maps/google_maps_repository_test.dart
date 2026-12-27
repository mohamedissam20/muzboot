import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/format_failures/format_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/modules/application/features/google_maps/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/features/google_maps/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/features/google_maps/data/repository_implementation/google_maps_repo_implementation.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/location_coordinates_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

void main() {
  late FakeRemoteDataSource remote;
  late FakeLocalDataSource local;

  GoogleMapsRepoImplementation buildRepository({
    Either<Failure, Unit> permissionResult = const Right(unit),
  }) {
    local.permissionResult = permissionResult;
    return GoogleMapsRepoImplementation(
      remoteDataSourceAbstraction: remote,
      localDataSourceAbstraction: local,
    );
  }

  setUp(() {
    remote = FakeRemoteDataSource();
    local = FakeLocalDataSource();
  });

  test('reverse geocoding joins non-empty address components', () async {
    remote.placeNameResponse = response({
      'display_name': 'Full provider address',
      'address': {
        'house_number': '8',
        'road': 'Tahrir Street',
        'city': 'Downtown',
        'state': 'Cairo Governorate',
        'country': 'Egypt',
      },
    });

    final result = await buildRepository().getPlaceName(
      currentLocation: const LocationCoordinatesEntity(
        latitude: 30.1,
        longitude: 31.2,
      ),
      cancelToken: CancelToken(),
    );

    expect(
      result.getOrElse(() => throw StateError('expected address')),
      '8, Tahrir Street, Downtown, Cairo Governorate, Egypt',
    );
  });

  test('reverse geocoding falls back to a provider display name', () async {
    remote.placeNameResponse = response({
      'display_name': '  Full provider address  ',
      'address': {},
    });

    final result = await buildRepository().getPlaceName(
      currentLocation: const LocationCoordinatesEntity(
        latitude: 30.1,
        longitude: 31.2,
      ),
      cancelToken: CancelToken(),
    );

    expect(
      result.getOrElse(() => throw StateError('expected address')),
      'Full provider address',
    );
  });

  test('reverse geocoding rejects malformed or empty responses', () async {
    for (final Object? payload in [
      null,
      [],
      <String, Object?>{'address': {}},
    ]) {
      remote.placeNameResponse = response(payload);

      final result = await buildRepository().getPlaceName(
        currentLocation: const LocationCoordinatesEntity(
          latitude: 30.1,
          longitude: 31.2,
        ),
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<SchemaValidationFailure>(),
      );
    }
  });

  test('search parses numeric and string coordinates', () async {
    remote.searchedPlacesResponse = response([
      {'lat': '29.315', 'lon': '30.852', 'display_name': 'Fayoum, Egypt'},
      {'lat': 30.1, 'lon': 31.2, 'display_name': 'Cairo, Egypt'},
    ]);

    final result = await buildRepository().getSearchedPlaces(
      searchText: 'Fayoum',
      cancelToken: CancelToken(),
    );

    final places = result.getOrElse(() => throw StateError('expected places'));
    expect(places, hasLength(2));
    expect(places.first.lat, 29.315);
    expect(places.first.lon, 30.852);
    expect(places.last.displayName, 'Cairo, Egypt');
  });

  test('search rejects a malformed list or any malformed result', () async {
    for (final Object? payload in [
      {'unexpected': true},
      [
        {'lat': '29.3', 'lon': '30.8', 'display_name': 'Valid'},
        {'lat': 'north', 'lon': '30.8', 'display_name': 'Invalid'},
      ],
      [
        {'lat': 91, 'lon': 30, 'display_name': 'Out of range'},
      ],
      [
        {'lat': 29, 'lon': 30, 'display_name': '  '},
      ],
    ]) {
      remote.searchedPlacesResponse = response(payload);

      final result = await buildRepository().getSearchedPlaces(
        searchText: 'Fayoum',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<SchemaValidationFailure>(),
      );
    }
  });

  test('remote provider failures are returned without replacement', () async {
    final Failure expectedFailure = UnknownFailure(
      message: 'Network unavailable.',
    );
    remote.placeNameFailure = expectedFailure;
    remote.searchedPlacesFailure = expectedFailure;
    remote.updateLocationFailure = expectedFailure;
    final GoogleMapsRepoImplementation repository = buildRepository();

    final Either<Failure, String> placeNameResult = await repository
        .getPlaceName(
          currentLocation: const LocationCoordinatesEntity(
            latitude: 30.1,
            longitude: 31.2,
          ),
          cancelToken: CancelToken(),
        );
    final Either<Failure, List<LocationLatLngAndDisplayNameEntity>>
    searchResult = await repository.getSearchedPlaces(
      searchText: 'Cairo',
      cancelToken: CancelToken(),
    );
    final Either<Failure, Unit> updateResult = await repository.updateLocation(
      locationLatLngAndDisplayNameEntity: LocationLatLngAndDisplayNameEntity(
        lat: 30.1,
        lon: 31.2,
        displayName: 'Cairo, Egypt',
      ),
      userId: 'user-1',
      cancelToken: CancelToken(),
    );

    expect(
      placeNameResult.swap().getOrElse(
        () => throw StateError('expected failure'),
      ),
      same(expectedFailure),
    );
    expect(
      searchResult.swap().getOrElse(() => throw StateError('expected failure')),
      same(expectedFailure),
    );
    expect(
      updateResult.swap().getOrElse(() => throw StateError('expected failure')),
      same(expectedFailure),
    );
  });

  test(
    'profile update writes coordinates and only the expected Firestore fields',
    () async {
      final result = await buildRepository().updateLocation(
        locationLatLngAndDisplayNameEntity: LocationLatLngAndDisplayNameEntity(
          lat: 30,
          lon: 31,
          displayName: 'Cairo, Egypt',
        ),
        userId: 'user-1',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(remote.updatedUserId, 'user-1');
      expect(remote.updatedFields, [
        'user_lat',
        'user_lng',
        'user_writtenLocation',
      ]);
      expect(remote.updatedData?['fields'], {
        'user_lat': {'integerValue': 30},
        'user_lng': {'integerValue': 31},
        'user_writtenLocation': {'stringValue': 'Cairo, Egypt'},
      });
    },
  );

  test('permission denial prevents a platform location read', () async {
    final repository = buildRepository(
      permissionResult: Left(
        LocationPermissionFailure(
          rawError: StateError('denied'),
          stackTrace: StackTrace.current,
        ),
      ),
    );

    final result = await repository.getUserCurrentPosition();

    expect(result.isLeft(), isTrue);
    expect(local.permissionRequestCalls, 1);
    expect(local.currentPositionCalls, 0);
  });

  test('granted permission reads a deterministic fake position', () async {
    local.currentPosition = fakePosition();

    final result = await buildRepository().getUserCurrentPosition();

    expect(
      result.getOrElse(() => throw StateError('expected position')),
      const LocationCoordinatesEntity(latitude: 30.1, longitude: 31.2),
    );
    expect(local.permissionRequestCalls, 1);
    expect(local.currentPositionCalls, 1);
  });
}

Response<dynamic> response(Object? data) => Response<dynamic>(
  requestOptions: RequestOptions(path: '/fake'),
  statusCode: 200,
  data: data,
);

Position fakePosition() => Position(
  longitude: 31.2,
  latitude: 30.1,
  timestamp: DateTime.utc(2026),
  accuracy: 4,
  altitude: 20,
  altitudeAccuracy: 1,
  heading: 0,
  headingAccuracy: 1,
  speed: 0,
  speedAccuracy: 1,
  isMocked: true,
);

class FakeRemoteDataSource implements RemoteDataSourceAbstraction {
  Response<dynamic> placeNameResponse = response({
    'display_name': 'Fayoum, Egypt',
    'address': {},
  });
  Response<dynamic> searchedPlacesResponse = response(<Object?>[]);
  String? updatedUserId;
  Map<String, dynamic>? updatedData;
  List<String>? updatedFields;
  Failure? placeNameFailure;
  Failure? searchedPlacesFailure;
  Failure? updateLocationFailure;

  @override
  Future<Either<Failure, Response>> getPlaceName({
    required LocationCoordinatesEntity currentLocation,
    required CancelToken cancelToken,
  }) async {
    if (placeNameFailure != null) return Left(placeNameFailure!);
    return Right(placeNameResponse);
  }

  @override
  Future<Either<Failure, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    if (searchedPlacesFailure != null) return Left(searchedPlacesFailure!);
    return Right(searchedPlacesResponse);
  }

  @override
  Future<Either<Failure, Response>> updateLocation({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fields,
    required CancelToken cancelToken,
  }) async {
    if (updateLocationFailure != null) return Left(updateLocationFailure!);
    updatedUserId = userId;
    updatedData = data;
    updatedFields = fields;
    return Right(response(<String, Object?>{}));
  }
}

class FakeLocalDataSource implements LocalDataSourceAbstraction {
  Position currentPosition = fakePosition();
  Either<Failure, Unit> permissionResult = const Right(unit);
  int permissionRequestCalls = 0;
  int currentPositionCalls = 0;

  @override
  Future<Either<Failure, Unit>> requestLocationPermission() async {
    permissionRequestCalls++;
    return permissionResult;
  }

  @override
  Future<Either<Failure, Position>> getCurrentPosition() async {
    currentPositionCalls++;
    return Right(currentPosition);
  }
}
