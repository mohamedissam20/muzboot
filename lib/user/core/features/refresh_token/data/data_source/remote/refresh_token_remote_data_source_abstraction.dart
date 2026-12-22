import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class RefreshTokenRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  });
}
