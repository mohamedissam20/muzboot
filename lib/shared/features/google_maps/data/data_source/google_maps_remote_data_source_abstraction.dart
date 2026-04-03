import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';
import 'package:dartz/dartz.dart';

abstract class GoogleMapsRemoteDataSourceAbstraction {
  Future<String> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  });

  Future<List<LocationModel>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Position> getUserCurrentPosition();

  Future<Unit> setUserLocation({
    required String accessToken,
    required LocationModel locationModel,
    required String userId,
    required CancelToken cancelToken,
  });
}
