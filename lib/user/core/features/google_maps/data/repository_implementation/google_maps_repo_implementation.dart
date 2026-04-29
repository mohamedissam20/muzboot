import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../error/app_error.dart';
import '../../domain/entities/searched_location_entity.dart';
import '../../domain/repository_abstraction/google_maps_repo_abstraction.dart';
import '../data_source/google_maps_remote_data_source_abstraction.dart';
import '../models/location_lat_lng_and_display_name_model.dart';

class GoogleMapsRepoImplementation implements GoogleMapsRepoAbstraction {
  final GoogleMapsRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GoogleMapsRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<AppError, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.getPlaceName(
      currentLocation: currentLocation,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.getSearchedPlaces(
      searchText: searchText,
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => Left(failure),
      (locations) {
        final List<LocationLatLngAndDisplayNameEntity>
        locationLatLngAndDisplayNameEntities = locations
            .map(
              (location) => LocationLatLngAndDisplayNameEntity(
                lat: location.lat,
                lon: location.lon,
                displayName: location.displayName,
              ),
            )
            .toList();
        return Right(locationLatLngAndDisplayNameEntities);
      },
    );
  }

  @override
  Future<Either<AppError, Position>> getUserCurrentPosition() {
    return remoteDataSourceAbstraction.getUserCurrentPosition();
  }

  @override
  Future<Either<AppError, Unit>> setUserLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.setUserLocation(
      locationLatLngAndDisplayNameModel: LocationLatLngAndDisplayNameModel(
        lat: locationLatLngAndDisplayNameEntity.lat,
        lon: locationLatLngAndDisplayNameEntity.lon,
        displayName: locationLatLngAndDisplayNameEntity.displayName,
      ),
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
