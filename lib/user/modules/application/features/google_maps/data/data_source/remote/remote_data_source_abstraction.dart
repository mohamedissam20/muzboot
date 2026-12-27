import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/location_coordinates_entity.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> getPlaceName({
    required LocationCoordinatesEntity currentLocation,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> updateLocation({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fields,
    required CancelToken cancelToken,
  });
}
