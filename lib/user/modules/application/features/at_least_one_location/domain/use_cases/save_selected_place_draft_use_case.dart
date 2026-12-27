import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

import '../repository_abstraction/at_least_one_location_repository_abstraction.dart';

class SaveSelectedPlaceDraftUseCase {
  final AtLeastOneLocationRepositoryAbstraction
  atLeastOneLocationRepositoryAbstraction;

  SaveSelectedPlaceDraftUseCase({
    required this.atLeastOneLocationRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call({
    required String accountId,
    required LocationLatLngAndDisplayNameEntity location,
  }) {
    return atLeastOneLocationRepositoryAbstraction.saveSelectedPlace(
      accountId: accountId,
      location: location,
    );
  }
}
