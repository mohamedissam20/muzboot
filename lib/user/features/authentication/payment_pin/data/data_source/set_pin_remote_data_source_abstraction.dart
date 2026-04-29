import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class SetPinRemoteDataSourceAbstraction {
  Future<Either<AppError, Unit>> setPin({
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  });
}
