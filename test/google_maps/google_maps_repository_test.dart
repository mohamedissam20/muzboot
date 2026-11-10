import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/format_failures/format_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:shopping/user/features/google_maps/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/google_maps/data/repository_implementation/google_maps_repo_implementation.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

void main() {
  late _FakeRemoteDataSource remote;

  GoogleMapsRepoImplementation buildRepository({
    Either<Failure, Unit> permissionResult = const Right(unit),
  }) => GoogleMapsRepoImplementation(
    remoteDataSourceAbstraction: remote,
    permissionHandler: _FakePermissionHandler(permissionResult),
  );

  setUp(() {
    remote = _FakeRemoteDataSource();
  });

  test('reverse geocoding joins non-empty address components', () async {
    remote.placeNameResponse = _response({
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
      currentLocation: const LatLng(30.1, 31.2),
      cancelToken: CancelToken(),
    );

    expect(
      result.getOrElse(() => throw StateError('expected address')),
      '8, Tahrir Street, Downtown, Cairo Governorate, Egypt',
    );
  });

  test('reverse geocoding falls back to a provider display name', () async {
    remote.placeNameResponse = _response({
      'display_name': '  Full provider address  ',
      'address': {},
    });

    final result = await buildRepository().getPlaceName(
      currentLocation: const LatLng(30.1, 31.2),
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
      remote.placeNameResponse = _response(payload);

      final result = await buildRepository().getPlaceName(
        currentLocation: const LatLng(30.1, 31.2),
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
    remote.searchedPlacesResponse = _response([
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
      remote.searchedPlacesResponse = _response(payload);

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
    expect(remote.currentPositionCalls, 0);
  });

  test('granted permission reads a deterministic fake position', () async {
    remote.position = _position();

    final result = await buildRepository().getUserCurrentPosition();

    expect(
      result.getOrElse(() => throw StateError('expected position')),
      same(remote.position),
    );
    expect(remote.currentPositionCalls, 1);
  });
}

Response<dynamic> _response(Object? data) => Response<dynamic>(
  requestOptions: RequestOptions(path: '/fake'),
  statusCode: 200,
  data: data,
);

Position _position() => Position(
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

class _FakeRemoteDataSource implements RemoteDataSourceAbstraction {
  Response<dynamic> placeNameResponse = _response({
    'display_name': 'Fayoum, Egypt',
    'address': {},
  });
  Response<dynamic> searchedPlacesResponse = _response(<Object?>[]);
  Position position = _position();
  int currentPositionCalls = 0;
  String? updatedUserId;
  Map<String, dynamic>? updatedData;
  List<String>? updatedFields;

  @override
  Future<Either<Failure, Response>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async => Right(placeNameResponse);

  @override
  Future<Either<Failure, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async => Right(searchedPlacesResponse);

  @override
  Future<Either<Failure, Response>> updateLocation({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fields,
    required CancelToken cancelToken,
  }) async {
    updatedUserId = userId;
    updatedData = data;
    updatedFields = fields;
    return Right(_response(<String, Object?>{}));
  }

  @override
  Future<Either<Failure, Position>> getCurrentPosition() async {
    currentPositionCalls++;
    return Right(position);
  }
}

class _FakePermissionHandler implements PermissionHandlerService {
  const _FakePermissionHandler(this.result);

  final Either<Failure, Unit> result;

  @override
  Future<Either<Failure, Unit>> requestPermission({
    required AppPermissionType type,
  }) async => result;
}
