import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class LoadMoreCategoryProductsUseCase{
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const LoadMoreCategoryProductsUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,ProductListAndLoadMoreEntity>> call({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken,})=> repositoryAbstraction.loadMoreCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, categoryProductsListLength: categoryProductsListLength, cancelToken: cancelToken,);
}