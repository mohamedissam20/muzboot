import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/set_pin/data/data_source/set_pin_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/set_pin/domain/repository_abstraction/set_pin_repo_abstraction.dart';

class SetPinRepoImplementation implements SetPinRepoAbstraction {
  final SetPinRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SetPinRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, Unit>> setPin({
    required String accessToken,
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.setPin(
        accessToken: accessToken,
        pin: pin,
        userId: userId,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
