import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

abstract class GetPlaceNameRepoAbstraction {
  Future<Either<Failure, String>> getPlaceName({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  });
}
