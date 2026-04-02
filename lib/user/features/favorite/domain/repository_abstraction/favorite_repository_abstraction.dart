import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

abstract class FavoriteRepositoryAbstraction {
  Future<Either<Failure, Unit>> deleteFakeLike({
    required String accessToken,
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, OfferWithRealProductsValues>> getOffer({
    required String? accessToken,
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, ProductWithRealValues>> getProduct({
    required String? accessToken,
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  });
}
