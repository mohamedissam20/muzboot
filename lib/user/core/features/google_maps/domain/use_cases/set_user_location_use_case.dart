import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../entities/searched_location_entity.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class SetUserLocationUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  SetUserLocationUseCase({required this.repoAbstraction});

  Future<Either<AppError, Unit>> call({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.setUserLocation(
      locationLatLngAndDisplayNameEntity: locationLatLngAndDisplayNameEntity,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
