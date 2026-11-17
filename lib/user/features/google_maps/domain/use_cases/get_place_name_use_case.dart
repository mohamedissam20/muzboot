import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../entities/location_coordinates_entity.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class GetPlaceNameUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetPlaceNameUseCase({required this.repoAbstraction});

  Future<Either<Failure, String>> call({
    required LocationCoordinatesEntity currentLocation,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getPlaceName(
      currentLocation: currentLocation,
      cancelToken: cancelToken,
    );
  }
}
