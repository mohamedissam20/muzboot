import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/create_brand/domain/repository_abstraction/create_brand_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';

class GetPartitionBrandsNamesUseCase{
  final CreateBrandRepositoryAbstraction repositoryAbstraction;
  const GetPartitionBrandsNamesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<String>>> call({required String partitionId, required CancelToken cancelToken}) => repositoryAbstraction.getPartitionBrandsNames(partitionId: partitionId, cancelToken: cancelToken);
}