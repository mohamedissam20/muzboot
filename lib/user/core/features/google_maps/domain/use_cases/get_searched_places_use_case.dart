import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import '../entities/searched_location_entity.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class GetSearchedPlacesUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetSearchedPlacesUseCase({required this.repoAbstraction});

  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>> call({
    required String searchText,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getSearchedPlaces(
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}
