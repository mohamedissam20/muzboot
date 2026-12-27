import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

import '../repository_abstraction/at_least_one_location_repository_abstraction.dart';

class GetSelectedPlaceDraftUseCase {
  final AtLeastOneLocationRepositoryAbstraction
  atLeastOneLocationRepositoryAbstraction;

  GetSelectedPlaceDraftUseCase({
    required this.atLeastOneLocationRepositoryAbstraction,
  });

  Future<Either<Failure, LocationLatLngAndDisplayNameEntity?>> call({
    required String accountId,
  }) {
    return atLeastOneLocationRepositoryAbstraction.getSelectedPlace(
      accountId: accountId,
    );
  }
}
