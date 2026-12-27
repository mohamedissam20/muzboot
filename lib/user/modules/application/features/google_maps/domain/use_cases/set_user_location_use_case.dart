import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../entities/searched_location_entity.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class UpdateUserLocationUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  UpdateUserLocationUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.updateLocation(
      locationLatLngAndDisplayNameEntity: locationLatLngAndDisplayNameEntity,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
