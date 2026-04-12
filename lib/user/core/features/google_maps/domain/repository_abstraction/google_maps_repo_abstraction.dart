import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

import '../entities/searched_location_entity.dart';

abstract class GoogleMapsRepoAbstraction {
  Future<Either<Failure, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Position>> getUserCurrentPosition();

  Future<Either<Failure, Unit>> setUserLocation({
    required String accessToken,
    required LocationLatLngAndDisplayNameEntity locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  });
}
