import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';

import '../repository_abstraction/brand_items_repository_abstraction.dart';

class GetCategoryProductsUseCase {
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetCategoryProductsUseCase({required this.repositoryAbstraction});

  Future<List<Either<Failure, Map<String,ProductListAndLoadMoreEntity>>>> call({
    required String partitionId,
    required String brandId,
    required List<String> categoriesIds,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getCategoryProducts(
      partitionId: partitionId,
      brandId: brandId,
      categoriesIds: categoriesIds,
      cancelToken: cancelToken,
    );
  }
}
