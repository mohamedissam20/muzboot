import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/shared/features/google_maps/domain/repo_abstraction/google_maps_repo_abstraction.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../../../../failures/failure_mapper.dart';
import '../data_source/google_maps_remote_data_source_abstraction.dart';

class GoogleMapsRepoImplement extends GoogleMapsRepoAbstraction {
  final GoogleMapsRemoteDataSourceAbstraction
  googleMapsRemoteDataSourceAbstraction;

  GoogleMapsRepoImplement({
    required this.googleMapsRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, String>> getPlaceName({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) async {
    try {
      final String result = await googleMapsRemoteDataSourceAbstraction
          .getPlaceName(
            latLng: latLng,
            currentCancelMoveToken: currentCancelMoveToken,
          );
      return Right(result);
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
      final List<LocationEntity> result =
          await googleMapsRemoteDataSourceAbstraction.getSearchedPlaces(
            searchText: searchText,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Position>> getUserCurrentPosition() async {
    try {
      final Position result = await googleMapsRemoteDataSourceAbstraction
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
      final Unit result = await googleMapsRemoteDataSourceAbstraction
          .setUserLocation(
            accessToken: accessToken,
            locationModel: LocationModel(
              lat: locationEntity.lat,
              lon: locationEntity.lon,
              displayName: locationEntity.displayName,
            ),
            userId: userId,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
