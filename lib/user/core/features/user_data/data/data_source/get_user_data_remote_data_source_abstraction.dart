import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class GetUserDataRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
