import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/partition_entity.dart';

abstract class HomeRepositoryAbstraction {
  Future<Either<Failure, List>> getBanners({required CancelToken cancelToken});

  Future<Either<Failure, List>> getTopRated({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  });
}
