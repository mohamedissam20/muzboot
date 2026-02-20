import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/submit_offer/data/data_source/submit_offer_remote_data_source_abstraction.dart';
import 'package:shopping/shared/network_services/get_brand_offers_names_helper.dart';
import 'package:shopping/shared/network_services/submit_offer_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';

class SubmitOfferRemoteDataSourceImplementation implements SubmitOfferRemoteDataSourceAbstraction{

  final GetBrandOffersNamesHelper getBrandOffersNamesHelper;
  final SubmitOfferHelper submitOfferHelper;

  const SubmitOfferRemoteDataSourceImplementation({
    required this.getBrandOffersNamesHelper,
    required this.submitOfferHelper,
  });

  @override
  Future<List<String>> getBrandOffersNames({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken})async {
    final Either<Failure, List<String>> result = await getBrandOffersNamesHelper.getBrandOffersNames(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<String> offersNames) => offersNames,
    );
  }

  @override
  Future<Unit> submitOffer({required String? accessToken, required OfferModel offerModel, required CancelToken cancelToken})async {
    final Either<Failure,Unit > result = await submitOfferHelper.submitOffer(accessToken: accessToken, offerModel: offerModel, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (_) => unit,
    );
  }



}