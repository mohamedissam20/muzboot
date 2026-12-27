import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/location_coordinates_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

import '../../domain/repository_abstraction/google_maps_repo_abstraction.dart';
import '../data_source/local/local_data_source_abstraction.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';
import '../models/location_lat_lng_and_display_name_model.dart';

class GoogleMapsRepoImplementation implements GoogleMapsRepoAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  GoogleMapsRepoImplementation({
    required this.remoteDataSourceAbstraction,
    required this.localDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, String>> getPlaceName({
    required LocationCoordinatesEntity currentLocation,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .getPlaceName(
          currentLocation: currentLocation,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a reverse geocoding failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a reverse geocoding response'),
    );
    try {
      final Map<String, dynamic> payload = requireStringKeyedMap(
        response.data,
        description: 'reverse geocoding response',
      );
      final Map<String, dynamic>? addressValue = payload['address'] is Map
          ? requireStringKeyedMap(
              payload['address'],
              description: 'reverse geocoding address',
            )
          : null;
      final List<String> addressParts = <String?>[
        nonEmptyString(addressValue?['house_number']),
        nonEmptyString(addressValue?['road']) ??
            nonEmptyString(addressValue?['pedestrian']),
        nonEmptyString(addressValue?['village']) ??
            nonEmptyString(addressValue?['town']) ??
            nonEmptyString(addressValue?['city']) ??
            nonEmptyString(addressValue?['municipality']),
        nonEmptyString(addressValue?['state']),
        nonEmptyString(addressValue?['country']),
      ].whereType<String>().toSet().toList();
      final String? displayName = nonEmptyString(payload['display_name']);
      final String placeName = addressParts.isNotEmpty
          ? addressParts.join(', ')
          : displayName ?? '';

      if (placeName.isEmpty) {
        throw const FormatException(
          'Schema validation failed: reverse geocoding response has no address.',
        );
      }

      return Right(placeName);
    } on FormatException catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .getSearchedPlaces(searchText: searchText, cancelToken: cancelToken);

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a place search failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected place search results'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! List) {
        throw const FormatException(
          'Schema validation failed: place search response must be a list.',
        );
      }

      final List<LocationLatLngAndDisplayNameEntity> locations =
          <LocationLatLngAndDisplayNameEntity>[];
      for (final Object? item in responseData) {
        final Map<String, dynamic> place = requireStringKeyedMap(
          item,
          description: 'place search result',
        );
        locations.add(
          LocationLatLngAndDisplayNameModel.fromJson(place).toEntity(),
        );
      }

      return Right(locations);
    } on FormatException catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> baseFields = {
      UserModel.latEndPoint: FirestoreMapper.firestoreValue(
        locationLatLngAndDisplayNameEntity.lat,
      ),
      UserModel.lngEndPoint: FirestoreMapper.firestoreValue(
        locationLatLngAndDisplayNameEntity.lon,
      ),
      UserModel.writtenLocationEndPoint: FirestoreMapper.firestoreValue(
        locationLatLngAndDisplayNameEntity.displayName,
      ),
    };
    final Map<String, dynamic> data = {'fields': baseFields};

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .updateLocation(
          data: data,
          userId: userId,
          fields: baseFields.keys.toList()..sort(),
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a profile update failure'),
        ),
      );
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, LocationCoordinatesEntity>>
  getUserCurrentPosition() async {
    final Either<Failure, Unit> permissionResult =
        await localDataSourceAbstraction.requestLocationPermission();
    if (permissionResult.isLeft()) {
      return Left(
        permissionResult.swap().getOrElse(
          () => throw StateError('Expected a location permission failure'),
        ),
      );
    }

    final Either<Failure, Position> positionResult =
        await localDataSourceAbstraction.getCurrentPosition();
    if (positionResult.isLeft()) {
      return Left(
        positionResult.swap().getOrElse(
          () => throw StateError('Expected a current position failure'),
        ),
      );
    }

    final Position position = positionResult.getOrElse(
      () => throw StateError('Expected a current position'),
    );
    return Right(
      LocationCoordinatesEntity(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
    );
  }

  Map<String, dynamic> requireStringKeyedMap(
    Object? value, {
    required String description,
  }) {
    if (value is! Map) {
      throw FormatException(
        'Schema validation failed: $description is invalid.',
      );
    }

    final Map<String, dynamic> result = <String, dynamic>{};
    for (final Object? key in value.keys) {
      if (key is! String) {
        throw FormatException(
          'Schema validation failed: $description contains a non-string key.',
        );
      }
      result[key] = value[key];
    }
    return result;
  }

  String? nonEmptyString(Object? value) {
    if (value is! String) return null;
    final String normalizedValue = value.trim();
    return normalizedValue.isEmpty ? null : normalizedValue;
  }
}
