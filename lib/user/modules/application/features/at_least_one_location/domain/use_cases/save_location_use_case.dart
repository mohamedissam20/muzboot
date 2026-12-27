import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/entities/location_entity.dart';

import '../repository_abstraction/at_least_one_location_repository_abstraction.dart';

class SaveLocationUseCase {
  final AtLeastOneLocationRepositoryAbstraction
  atLeastOneLocationRepositoryAbstraction;

  SaveLocationUseCase({required this.atLeastOneLocationRepositoryAbstraction});

  Future<Either<Failure, LocationEntity>> call({
    required String accountId,
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  }) {
    return atLeastOneLocationRepositoryAbstraction.saveLocation(
      accountId: accountId,
      latitude: latitude,
      longitude: longitude,
      name: name,
      written: written,
      cancelToken: cancelToken,
    );
  }
}
