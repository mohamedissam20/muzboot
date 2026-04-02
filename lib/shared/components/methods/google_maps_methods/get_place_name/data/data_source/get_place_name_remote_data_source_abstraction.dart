import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class GetPlaceNameRemoteDataSourceAbstraction {
  Future<String> getPlaceName({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  });
}
