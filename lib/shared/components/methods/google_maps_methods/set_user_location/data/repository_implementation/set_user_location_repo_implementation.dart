import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/set_user_location/data/data_source/set_user_location_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/set_user_location/domain/repository_abstraction/set_user_location_repo_abstraction.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';

class SetUserLocationRepoImplementation
    implements SetUserLocationRepoAbstraction {
  final SetUserLocationRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SetUserLocationRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> setUserLocation({
    required String accessToken,
    required LocationEntity locationEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.setUserLocation(
        accessToken: accessToken,
        locationModel: LocationModel(
          lat: locationEntity.lat,
          lon: locationEntity.lon,
          displayName: locationEntity.displayName,
        ),
        userId: userId,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
