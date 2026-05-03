import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:dio/dio.dart';

abstract class RefreshTokenRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> refreshToken({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
