import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:dio/dio.dart';

abstract class RefreshTokenRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> refreshToken({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
