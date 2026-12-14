import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/at_least_one_location/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/at_least_one_location/domain/repository_abstraction/at_least_one_location_draft_repository_abstraction.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

class AtLeastOneLocationDraftRepositoryImplementation
    implements AtLeastOneLocationDraftRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  const AtLeastOneLocationDraftRepositoryImplementation({
    required this.localDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, LocationLatLngAndDisplayNameEntity?>>
  getSelectedPlace({required String accountId}) {
    return localDataSourceAbstraction.getSelectedPlace(accountId: accountId);
  }

  @override
  Future<Either<Failure, Unit>> saveSelectedPlace({
    required String accountId,
    required LocationLatLngAndDisplayNameEntity location,
  }) {
    return localDataSourceAbstraction.saveSelectedPlace(
      accountId: accountId,
      location: location,
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteSelectedPlace({
    required String accountId,
  }) {
    return localDataSourceAbstraction.deleteSelectedPlace(accountId: accountId);
  }
}
