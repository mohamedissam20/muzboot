import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/entities/location_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

abstract interface class AtLeastOneLocationRepositoryAbstraction {
  Future<Either<Failure, LocationEntity>> saveLocation({
    required String accountId,
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> skipLocation({
    required String accountId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, LocationLatLngAndDisplayNameEntity?>>
  getSelectedPlace({required String accountId});

  Future<Either<Failure, Unit>> saveSelectedPlace({
    required String accountId,
    required LocationLatLngAndDisplayNameEntity location,
  });
}
