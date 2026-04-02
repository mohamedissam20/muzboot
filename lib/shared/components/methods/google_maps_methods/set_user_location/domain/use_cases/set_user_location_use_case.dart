import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/set_user_location/domain/repository_abstraction/set_user_location_repo_abstraction.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';

class SetUserLocationUseCase {
  final SetUserLocationRepoAbstraction repoAbstraction;

  SetUserLocationUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required LocationEntity locationEntity,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.setUserLocation(
      accessToken: accessToken,
      locationEntity: locationEntity,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
