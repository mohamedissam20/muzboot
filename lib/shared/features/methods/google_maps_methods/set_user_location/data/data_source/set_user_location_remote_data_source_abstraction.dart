import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';

abstract class SetUserLocationRemoteDataSourceAbstraction {
  Future<Unit> setUserLocation({
    required String accessToken,
    required LocationModel locationModel,
    required String userId,
    required CancelToken cancelToken,
  });
}
