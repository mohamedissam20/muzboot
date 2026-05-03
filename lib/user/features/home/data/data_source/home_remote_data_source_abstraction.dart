import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class HomeRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> getBanners({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> getTopRated({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> getPartitions({
    required CancelToken cancelToken,
  });
}
