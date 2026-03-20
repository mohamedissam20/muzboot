import 'package:dartz/dartz.dart';
import 'package:shopping/shared/features/google_maps/domain/repo_abstraction/google_maps_repo_abstraction.dart';
import '../../../../failures/failure_abstract_class.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:dio/dio.dart';

class GetPlaceNameUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetPlaceNameUseCase({required this.repoAbstraction});

  Future<Either<Failure, String>> call({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) => repoAbstraction.getPlaceName(
    latLng: latLng,
    currentCancelMoveToken: currentCancelMoveToken,
  );
}
