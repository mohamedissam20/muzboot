import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/features/google_maps/domain/repo_abstraction/google_maps_repo_abstraction.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../entities/searched_location_entity.dart';

class SetUserLocationUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;
  const SetUserLocationUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required LocationEntity locationEntity,
    required String userId,
    required CancelToken cancelToken,
  }) => repoAbstraction.setUserLocation(
    accessToken: accessToken,
    locationEntity: locationEntity,
    userId: userId,
    cancelToken: cancelToken,
  );
}
