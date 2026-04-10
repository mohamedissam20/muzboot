import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brands/domain/repository_abstraction/brands_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/brand/brand_entity.dart';

class GetBrandsUseCase {
  final BrandsRepositoryAbstraction repositoryAbstraction;
  const GetBrandsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List<BrandEntity>>> call({
    required String? accessToken,
    required String partitionId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.getBrands(
    accessToken: accessToken,
    partitionId: partitionId,
    cancelToken: cancelToken,
  );
}
