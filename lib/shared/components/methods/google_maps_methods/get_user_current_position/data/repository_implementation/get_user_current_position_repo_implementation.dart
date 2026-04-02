import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_user_current_position/data/data_source/get_user_current_position_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_user_current_position/domain/repository_abstraction/get_user_current_position_repo_abstraction.dart';

class GetUserCurrentPositionRepoImplementation
    implements GetUserCurrentPositionRepoAbstraction {
  final GetUserCurrentPositionRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  GetUserCurrentPositionRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Position>> getUserCurrentPosition() async {
    try {
      final Position result = await remoteDataSourceAbstraction
          .getUserCurrentPosition();
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
