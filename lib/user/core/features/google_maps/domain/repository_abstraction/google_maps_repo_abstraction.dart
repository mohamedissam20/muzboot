import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/error/app_error.dart';

import '../entities/searched_location_entity.dart';

abstract class GoogleMapsRepoAbstraction {
  Future<Either<AppError, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Position>> getUserCurrentPosition();

  Future<Either<AppError, Unit>> setUserLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  });
}
