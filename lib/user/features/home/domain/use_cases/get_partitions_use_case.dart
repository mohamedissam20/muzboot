import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_entity.dart';
import '../repository_abstraction/home_repository_abstraction.dart';

class GetPartitionsUseCase{
  final HomeRepositoryAbstraction repositoryAbstraction;
  const GetPartitionsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<PartitionEntity>>> call({required String? accessToken,required CancelToken cancelToken})=> repositoryAbstraction.getPartitions(accessToken: accessToken, cancelToken: cancelToken);
}