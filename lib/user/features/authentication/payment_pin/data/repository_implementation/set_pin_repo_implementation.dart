import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data_source/set_pin_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/repository_abstraction/set_pin_repo_abstraction.dart';

class SetPinRepoImplementation implements SetPinRepoAbstraction {
  final SetPinRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SetPinRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<AppError, Unit>> setPin({
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await remoteDataSourceAbstraction.setPin(
        pin: pin,
        userId: userId,
        cancelToken: cancelToken,
      );
  }
}
