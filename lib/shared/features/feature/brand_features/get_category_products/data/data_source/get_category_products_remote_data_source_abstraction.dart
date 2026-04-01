import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

abstract class GetCategoryProductsRemoteDataSourceAbstraction {
  Future<ProductListAndLoadMoreEntity> getCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  });
}

