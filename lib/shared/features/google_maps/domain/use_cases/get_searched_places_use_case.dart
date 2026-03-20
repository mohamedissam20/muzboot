import 'package:dartz/dartz.dart';
import 'package:shopping/shared/features/google_maps/domain/repo_abstraction/google_maps_repo_abstraction.dart';
import '../../../../failures/failure_abstract_class.dart';
import 'package:dio/dio.dart';

import '../entities/searched_location_entity.dart';

class GetSearchedPlacesUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetSearchedPlacesUseCase({required this.repoAbstraction});

  Future<Either<Failure, List<LocationEntity>>> call({
    required String searchText,
    required CancelToken cancelToken,
  }) => repoAbstraction.getSearchedPlaces(
    searchText: searchText,
    cancelToken: cancelToken,
  );
}
