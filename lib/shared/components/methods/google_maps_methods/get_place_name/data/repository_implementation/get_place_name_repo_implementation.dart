import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_place_name/data/data_source/get_place_name_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_place_name/domain/repository_abstraction/get_place_name_repo_abstraction.dart';

class GetPlaceNameRepoImplementation implements GetPlaceNameRepoAbstraction {
  final GetPlaceNameRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GetPlaceNameRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, String>> getPlaceName({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) async {
    try {
      final String result = await remoteDataSourceAbstraction.getPlaceName(
        latLng: latLng,
        currentCancelMoveToken: currentCancelMoveToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
