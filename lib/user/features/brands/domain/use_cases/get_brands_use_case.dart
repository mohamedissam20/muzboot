import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brands/domain/repository_abstraction/brands_repository_abstraction.dart';

import '../../../../core/failures/failure_abstract_class.dart';
import '../entities/brand_entity.dart';

class GetBrandsUseCase {
  final BrandsRepositoryAbstraction repositoryAbstraction;
  const GetBrandsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List<BrandEntity>>> call({
    required String partitionId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.getBrands(
    partitionId: partitionId,
    cancelToken: cancelToken,
  );
}
