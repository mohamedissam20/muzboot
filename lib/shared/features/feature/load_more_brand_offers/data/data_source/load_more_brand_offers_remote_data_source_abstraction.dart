import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

abstract class LoadMoreBrandOffersRemoteDataSourceAbstraction {
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  });
}

