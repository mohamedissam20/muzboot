import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';

import '../repository_abstraction/brand_items_repository_abstraction.dart';

class GetBrandItemsDataUseCase {
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetBrandItemsDataUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, BrandItemsData>> call({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getBrandItemsData(
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: cancelToken,
    );
  }
}
