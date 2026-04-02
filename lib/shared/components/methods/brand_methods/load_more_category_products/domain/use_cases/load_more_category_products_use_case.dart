import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/brand_methods/load_more_category_products/domain/repository_abstraction/load_more_category_products_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class LoadMoreCategoryProductsUseCase {
  final LoadMoreCategoryProductsRepoAbstraction repositoryAbstraction;
  const LoadMoreCategoryProductsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ProductListAndLoadMoreEntity>> call({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.loadMoreCategoryProducts(
      accessToken: accessToken,
      partitionId: partitionId,
      brandId: brandId,
      categoryId: categoryId,
      categoryProductsListLength: categoryProductsListLength,
      cancelToken: cancelToken,
    );
  }
}
