import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class GoogleMapsRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> setUserLocation({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fields,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Position>> getCurrentPosition();
}
