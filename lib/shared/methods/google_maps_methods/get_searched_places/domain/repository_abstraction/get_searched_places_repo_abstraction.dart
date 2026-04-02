import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/google_maps/entities/searched_location_entity.dart';

abstract class GetSearchedPlacesRepoAbstraction {
  Future<Either<Failure, List<LocationEntity>>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });
}
