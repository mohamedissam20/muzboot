import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../entities/searched_location_entity.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class GetSearchedPlacesUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetSearchedPlacesUseCase({required this.repoAbstraction});

  Future<Either<AppError, List<LocationLatLngAndDisplayNameEntity>>> call({
    required String searchText,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getSearchedPlaces(
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}
