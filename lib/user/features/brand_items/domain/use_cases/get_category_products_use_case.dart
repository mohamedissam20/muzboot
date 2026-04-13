import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';

import '../repository_abstraction/brand_items_repository_abstraction.dart';

class GetCategoryProductsUseCase {
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetCategoryProductsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ProductListAndLoadMoreEntity>> call({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getCategoryProducts(
      accessToken: accessToken,
      partitionId: partitionId,
      brandId: brandId,
      categoryId: categoryId,
      cancelToken: cancelToken,
    );
  }
}
