import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';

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
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<LocationEntity>>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<LocationModel> locations = await remoteDataSourceAbstraction
          .getSearchedPlaces(searchText: searchText, cancelToken: cancelToken);
      final List<LocationEntity> locationsEntity = locations
          .map(
            (location) => LocationEntity(
              lat: location.lat,
              lon: location.lon,
              displayName: location.displayName,
            ),
          )
          .toList();
      return Right(locationsEntity);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Position>> getUserCurrentPosition() async {
    try {
      final Position result = await remoteDataSourceAbstraction
          .getUserCurrentPosition();
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> setUserLocation({
    required String accessToken,
    required LocationEntity locationEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final LocationModel locationModel = LocationModel(
        lat: locationEntity.lat,
        lon: locationEntity.lon,
        displayName: locationEntity.displayName,
      );

      final Unit result = await remoteDataSourceAbstraction.setUserLocation(
        accessToken: accessToken,
        locationModel: locationModel,
        userId: userId,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
