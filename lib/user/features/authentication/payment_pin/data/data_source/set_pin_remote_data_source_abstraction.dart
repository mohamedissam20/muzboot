import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class SetPinRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> setPin({
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  });
}
