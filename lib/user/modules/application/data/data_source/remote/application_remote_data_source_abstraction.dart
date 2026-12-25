import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class ApplicationRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> getUserProfile({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> logout({required CancelToken cancelToken});
}
