import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/get_offer/data/data_source/get_offer_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/get_offer/network/get_offer_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';

class GetOfferRemoteDataSourceImplementation
    implements GetOfferRemoteDataSourceAbstraction {
  final GetOfferHelper getOfferHelper;

  const GetOfferRemoteDataSourceImplementation({required this.getOfferHelper});

  @override
  Future<OfferWithRealProductsValues> getOffer({
    required String? accessToken,
    required OfferAddressHeadersModel offerAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OfferWithRealProductsValues> result =
        await getOfferHelper.getOffer(
          accessToken: accessToken,
          offerAddressHeadersModel: offerAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferWithRealProductsValues offerWithRealProductsValues) =>
          offerWithRealProductsValues,
    );
  }
}
