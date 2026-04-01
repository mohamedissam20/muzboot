import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';

abstract class SetUserLocationRepoAbstraction {
  Future<Either<Failure, Unit>> setUserLocation({
    required String accessToken,
    required LocationEntity locationEntity,
    required String userId,
    required CancelToken cancelToken,
  });
}
