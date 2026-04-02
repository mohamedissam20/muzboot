import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';

abstract class GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  Future<List<RealValuesAbstractClass>> getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  });
}




