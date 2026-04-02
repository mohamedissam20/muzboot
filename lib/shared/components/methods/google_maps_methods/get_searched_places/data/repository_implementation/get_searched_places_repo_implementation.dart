import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_searched_places/data/data_source/get_searched_places_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_searched_places/domain/repository_abstraction/get_searched_places_repo_abstraction.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';

class GetSearchedPlacesRepoImplementation
    implements GetSearchedPlacesRepoAbstraction {
  final GetSearchedPlacesRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  GetSearchedPlacesRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, List<LocationEntity>>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<LocationEntity> result = await remoteDataSourceAbstraction
          .getSearchedPlaces(searchText: searchText, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
