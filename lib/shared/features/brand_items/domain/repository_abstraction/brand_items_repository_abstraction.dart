import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../../../../shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../shared_entities_and_models/item/real_values_abstract_class.dart';
import '../../../../shared_entities_and_models/item/product/product_with_real_values.dart';
import '../../../../shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';
import '../../../../shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

abstract class BrandItemsRepositoryAbstraction{
  Future<Either<Failure,List<String>>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,});
  Future<Either<Failure,ProductListAndLoadMoreEntity>> getCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken,});
  Future<Either<Failure,ProductListAndLoadMoreEntity>> loadMoreCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken,});
  Future<Either<Failure,OfferListAndLoadMoreEntity>> getBrandOffers({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,});
  Future<Either<Failure,OfferListAndLoadMoreEntity>> loadMoreBrandOffers({required String? accessToken, required String partitionId, required String brandId, required int brandOffersListLength, required CancelToken cancelToken,});
  Future<Either<Failure,ProductWithRealValues>> getProduct({required String? accessToken,required ProductAddressHeadersEntity productAddressHeadersEntity,required CancelToken cancelToken,});
  Future<Either<Failure,List<RealValuesAbstractClass>>> getSearchedProductsAndOffers({required String? accessToken,required String searchText, required CancelToken cancelToken,});
}