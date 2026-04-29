import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/error/app_error.dart';

import '../models/location_lat_lng_and_display_name_model.dart';

abstract class GoogleMapsRemoteDataSourceAbstraction {
  Future<Either<AppError, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<LocationLatLngAndDisplayNameModel>>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Position>> getUserCurrentPosition();

  Future<Either<AppError, Unit>> setUserLocation({
    required LocationLatLngAndDisplayNameModel
    locationLatLngAndDisplayNameModel,
    required String userId,
    required CancelToken cancelToken,
  });
}
