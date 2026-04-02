import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_searched_places/domain/repository_abstraction/get_searched_places_repo_abstraction.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';

class GetSearchedPlacesUseCase {
  final GetSearchedPlacesRepoAbstraction repoAbstraction;

  GetSearchedPlacesUseCase({required this.repoAbstraction});

  Future<Either<Failure, List<LocationEntity>>> call({
    required String searchText,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getSearchedPlaces(
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}
