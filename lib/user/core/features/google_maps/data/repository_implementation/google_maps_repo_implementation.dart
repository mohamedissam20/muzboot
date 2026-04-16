import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

import '../../domain/entities/searched_location_entity.dart';
import '../../domain/repository_abstraction/google_maps_repo_abstraction.dart';
import '../data_source/google_maps_remote_data_source_abstraction.dart';
import '../models/location_lat_lng_and_display_name_model.dart';

class GoogleMapsRepoImplementation implements GoogleMapsRepoAbstraction {
  final GoogleMapsRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GoogleMapsRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async {
    try {
      final String placeName = await remoteDataSourceAbstraction.getPlaceName(
        currentLocation: currentLocation,
        cancelToken: cancelToken,
      );
      return Right(placeName);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<LocationLatLngAndDisplayNameModel> locations =
          await remoteDataSourceAbstraction.getSearchedPlaces(
            searchText: searchText,
            cancelToken: cancelToken,
          );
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
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, Position>> getUserCurrentPosition() async {
    try {
      final Position result = await remoteDataSourceAbstraction
          .getUserCurrentPosition();
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> setUserLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final LocationLatLngAndDisplayNameModel
      locationLatLngAndDisplayNameModel = LocationLatLngAndDisplayNameModel(
        lat: locationLatLngAndDisplayNameEntity.lat,
        lon: locationLatLngAndDisplayNameEntity.lon,
        displayName: locationLatLngAndDisplayNameEntity.displayName,
      );

      final Unit result = await remoteDataSourceAbstraction.setUserLocation(
        locationLatLngAndDisplayNameModel: locationLatLngAndDisplayNameModel,
        userId: userId,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
