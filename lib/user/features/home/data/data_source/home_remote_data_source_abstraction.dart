import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class HomeRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> getBanners({
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> getTopRated({
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> getPartitions({
    required CancelToken cancelToken,
  });
}
