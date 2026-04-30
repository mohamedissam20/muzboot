import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/features/google_maps/domain/entities/move_place_entity.dart';
import 'package:shopping/user/core/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../../../error/app_error.dart';
import '../../domain/repository_abstraction/google_maps_repo_abstraction.dart';
import '../data_source/google_maps_remote_data_source_abstraction.dart';
import '../models/location_lat_lng_and_display_name_model.dart';

class GoogleMapsRepoImplementation implements GoogleMapsRepoAbstraction {
  final GoogleMapsRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final PermissionHandlerService permissionHandler;

  GoogleMapsRepoImplementation({
    required this.remoteDataSourceAbstraction,
    required this.permissionHandler,
  });

  @override
  Future<Either<AppError, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await remoteDataSourceAbstraction
        .getPlaceName(
          currentLocation: currentLocation,
          cancelToken: cancelToken,
        );

    return result.fold((failure) => Left(failure), (response) {
      PlacesAddresses address = PlacesAddresses.fromJson(
        response.data!['address'],
      );
      return Right(
        "${address.road ?? ""}? ${address.village ?? ""}? ${address.state ?? ""}",
      );
    });
  }

  @override
  Future<Either<AppError, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await remoteDataSourceAbstraction
        .getSearchedPlaces(searchText: searchText, cancelToken: cancelToken);

    return result.fold((failure) => Left(failure), (response) {
      final List data = response.data;

      final List<LocationLatLngAndDisplayNameEntity> locations = data
          .whereType<Map<String, dynamic>>()
          .map((x) => LocationLatLngAndDisplayNameModel.fromJson(x).toEntity())
          .toList();

      return Right(locations);
    });
  }

  @override
  Future<Either<AppError, Unit>> setUserLocation({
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

    final Map<String, dynamic> data = {"fields": baseFields};

    final Either<AppError, Response> result = await remoteDataSourceAbstraction
        .setUserLocation(
          data: data,
          userId: userId,
          fields: baseFields.keys.toList()..sort(),
          cancelToken: cancelToken,
        );

    return result.fold((AppError failure) => Left(failure), (_) => Right(unit));
  }

  @override
  Future<Either<AppError, Position>> getUserCurrentPosition() async {
    final Either<AppError, Unit> grantedResult = await permissionHandler
        .requestPermission(type: AppPermissionType.location);

    return await grantedResult.fold((AppError failure) => Left(failure), (
      _,
    ) async {
      final Either<AppError, Position> currentPositionResult =
          await remoteDataSourceAbstraction.getCurrentPosition();
      return currentPositionResult.fold(
        (AppError failure) => Left(failure),
        (Position position) => Right(position),
      );
    });
  }
}
