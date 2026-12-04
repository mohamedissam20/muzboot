import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Response<dynamic>>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
