import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class GoogleMapsRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> setUserLocation({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fields,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Position>> getCurrentPosition();
}
