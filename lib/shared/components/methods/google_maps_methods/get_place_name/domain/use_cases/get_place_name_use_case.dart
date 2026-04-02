import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_place_name/domain/repository_abstraction/get_place_name_repo_abstraction.dart';

class GetPlaceNameUseCase {
  final GetPlaceNameRepoAbstraction repoAbstraction;

  GetPlaceNameUseCase({required this.repoAbstraction});

  Future<Either<Failure, String>> call({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) {
    return repoAbstraction.getPlaceName(
      latLng: latLng,
      currentCancelMoveToken: currentCancelMoveToken,
    );
  }
}
