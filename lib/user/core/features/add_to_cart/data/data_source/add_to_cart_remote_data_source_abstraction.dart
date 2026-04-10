import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../shared_entities_and_models/cart/offer/cart_offer_model.dart';
import '../../../../shared_entities_and_models/cart/product/cart_product_model.dart';

abstract class AddToCartRemoteDataSourceAbstraction {
  Future<Unit> addProductToCart({
    required String accessToken,
    required String userId,
    required CartProductModel cartProductModel,
    required CancelToken cancelToken,
  });
  Future<Unit> addOfferToCart({
    required String accessToken,
    required String userId,
    required CartOfferModel cartOfferModel,
    required CancelToken cancelToken,
  });
  Future<CartProductModel?> checkCartProductExistence({
    required String accessToken,
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  });
  Future<CartOfferModel?> checkCartOfferExistence({
    required String accessToken,
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  });
  Future<bool> checkProductExistence({
    required String accessToken,
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<bool> checkOfferExistence({
    required String accessToken,
    required OfferAddressHeadersModel offerAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Unit> increaseCartProductQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Unit> increaseCartOfferQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  });
}
