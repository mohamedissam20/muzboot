import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../repository_abstraction/google_maps_repo_abstraction.dart';

class GetPlaceNameUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetPlaceNameUseCase({required this.repoAbstraction});

  Future<Either<AppError, String>> call({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) {
    return repoAbstraction.getPlaceName(
      currentLocation: latLng,
      cancelToken: currentCancelMoveToken,
    );
  }
}
