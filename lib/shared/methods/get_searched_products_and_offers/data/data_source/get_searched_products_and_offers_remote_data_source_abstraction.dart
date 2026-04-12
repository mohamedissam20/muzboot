import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

abstract class GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  Future<List<RealValuesAbstractClass>> getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  });
}




