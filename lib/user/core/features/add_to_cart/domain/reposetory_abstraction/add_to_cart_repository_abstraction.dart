import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';

import '../../../../shared_entities_and_models/cart/offer/cart_offer_entity.dart';
import '../../../../shared_entities_and_models/cart/product/cart_product_entity.dart';
import '../../../../../../shared/failures/failure_abstract_class.dart';

abstract class AddToCartRepositoryAbstraction {
  Future<Either<Failure, Unit>> addProductToCart({
    required String accessToken,
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> addOfferToCart({
    required String accessToken,
    required String userId,
    required CartOfferEntity cartOfferEntity,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, CartProductEntity?>> checkCartProductExistence({
    required String accessToken,
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, CartOfferEntity?>> checkCartOfferExistence({
    required String accessToken,
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, bool>> checkProductExistence({
    required String accessToken,
    required ProductAddressHeadersEntity productAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, bool>> checkOfferExistence({
    required String accessToken,
    required OfferAddressHeadersEntity offerAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> increaseCartProductQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> increaseCartOfferQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  });
}
