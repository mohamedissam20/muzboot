import 'package:dartz/dartz.dart';
import'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/searched_places_model.dart';

abstract class GoogleMapsRemoteDataSourceAbstraction{
  Future<String> getPlaceName({required LatLng latLng,required CancelToken currentCancelMoveToken});
  Future<List<LocationModel>> getSearchedPlaces({required String searchText, required CancelToken cancelToken,});
  Future<Position> getUserCurrentPosition();
  Future<Unit> setUserLocation({required String accessToken,required LocationModel locationModel,required String userId,required CancelToken cancelToken});
}