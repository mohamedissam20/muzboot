import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

abstract class BrandItemsRemoteDataSourceAbstraction{
  Future<List<String>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,});
  Future<ProductListAndLoadMoreEntity> getCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken,});
  Future<ProductListAndLoadMoreEntity> loadMoreCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken,});
  Future<OfferListAndLoadMoreEntity> getBrandOffers({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,});
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({required String? accessToken, required String partitionId, required String brandId, required int brandOffersListLength, required CancelToken cancelToken,});
  Future<List<OfferOrProductAbstractClass>> getSearchedProductsAndOffers({required String? accessToken,required String searchText, required CancelToken cancelToken,});
}