import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:dartz/dartz.dart';

import '../models/location_lat_lng_and_display_name_model.dart';


abstract class GoogleMapsRemoteDataSourceAbstraction {
  Future<String> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  });

  Future<List<LocationLatLngAndDisplayNameModel>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Position> getUserCurrentPosition();

  Future<Unit> setUserLocation({
    required String accessToken,
    required LocationLatLngAndDisplayNameModel locationLatLngAndDisplayNameModel,
    required String userId,
    required CancelToken cancelToken,
  });
}
