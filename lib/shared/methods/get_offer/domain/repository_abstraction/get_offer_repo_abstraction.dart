import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';

abstract class GetOfferRepoAbstraction {
  Future<Either<Failure, OfferWithRealProductsValues>> getOffer({
    required String? accessToken,
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  });
}

