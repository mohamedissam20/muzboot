import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class SetPinRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> setPin({
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  });
}
