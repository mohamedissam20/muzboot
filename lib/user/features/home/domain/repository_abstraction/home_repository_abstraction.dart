import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

import '../entities/partition_entity.dart';

abstract class HomeRepositoryAbstraction {
  Future<Either<AppError, List>> getBanners({required CancelToken cancelToken});

  Future<Either<AppError, List>> getTopRated({
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  });
}
