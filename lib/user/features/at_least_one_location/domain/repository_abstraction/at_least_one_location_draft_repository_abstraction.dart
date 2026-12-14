import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

abstract interface class AtLeastOneLocationDraftRepositoryAbstraction {
  Future<Either<Failure, LocationLatLngAndDisplayNameEntity?>>
  getSelectedPlace({required String accountId});

  Future<Either<Failure, Unit>> saveSelectedPlace({
    required String accountId,
    required LocationLatLngAndDisplayNameEntity location,
  });

  Future<Either<Failure, Unit>> deleteSelectedPlace({
    required String accountId,
  });
}
