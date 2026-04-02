import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_brand_offers/data/data_source/get_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_brand_offers/network/get_brand_offers_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class GetBrandOffersRemoteDataSourceImplementation
    implements GetBrandOffersRemoteDataSourceAbstraction {
  final GetBrandOffersHelper getBrandOffersHelper;

  const GetBrandOffersRemoteDataSourceImplementation({
    required this.getBrandOffersHelper,
  });

  @override
  Future<OfferListAndLoadMoreEntity> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result =
        await getBrandOffersHelper.getBrandOffers(
          accessToken: accessToken,
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) =>
          offerListAndLoadMoreModel,
    );
  }
}
