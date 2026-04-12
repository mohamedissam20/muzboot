import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import '../entities/searched_location_entity.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class SetUserLocationUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  SetUserLocationUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required LocationLatLngAndDisplayNameEntity locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.setUserLocation(
      accessToken: accessToken,
      locationLatLngAndDisplayNameEntity: locationLatLngAndDisplayNameEntity,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
