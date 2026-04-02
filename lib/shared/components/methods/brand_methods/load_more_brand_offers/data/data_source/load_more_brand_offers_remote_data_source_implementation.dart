import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/load_more_brand_offers/data/data_source/load_more_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/load_more_brand_offers/network/load_more_brand_offers_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class LoadMoreBrandOffersRemoteDataSourceImplementation
    implements LoadMoreBrandOffersRemoteDataSourceAbstraction {
  final LoadMoreBrandOffersHelper loadMoreBrandOffersHelper;

  const LoadMoreBrandOffersRemoteDataSourceImplementation({
    required this.loadMoreBrandOffersHelper,
  });

  @override
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result =
        await loadMoreBrandOffersHelper.loadMoreBrandOffers(
          accessToken: accessToken,
          partitionId: partitionId,
          brandId: brandId,
          brandOffersListLength: brandOffersListLength,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) =>
          offerListAndLoadMoreModel,
    );
  }
}
