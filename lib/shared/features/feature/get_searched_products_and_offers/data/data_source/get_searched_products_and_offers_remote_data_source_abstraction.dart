import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

abstract class GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  Future<List<OfferOrProductAbstractClass>> getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  });
}

