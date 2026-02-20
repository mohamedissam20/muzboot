import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

abstract class AddOfferRepositoryAbstraction{
  Future<Either<Failure,List<String>>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,});
  Future<Either<Failure,ProductListAndLoadMoreEntity>> getCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken,});
  Future<Either<Failure,ProductListAndLoadMoreEntity>> loadMoreCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken,});
  Future<Either<Failure,List<OfferOrProductAbstractClass>>> getSearchedProductsAndOffers({required String? accessToken,required String searchText, required CancelToken cancelToken,});
}