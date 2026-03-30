import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

abstract class LoadMoreCategoryProductsRemoteDataSourceAbstraction {
  Future<ProductListAndLoadMoreEntity> loadMoreCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  });
}

