import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/partition_entity.dart';
import '../repository_abstraction/home_repository_abstraction.dart';

class GetPartitionsUseCase {
  final HomeRepositoryAbstraction repositoryAbstraction;

  const GetPartitionsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List<PartitionEntity>>> call({
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getPartitions(cancelToken: cancelToken);
  }
}
