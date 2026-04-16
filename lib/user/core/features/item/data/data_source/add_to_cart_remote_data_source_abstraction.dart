import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import '../models/offers_models/cart_offer_model.dart';
import '../models/product_models/cart_product_model.dart';

abstract class AddToCartRemoteDataSourceAbstraction {
  Future<Unit> addProductToCart({
    required String userId,
    required CartProductModel cartProductModel,
    required CancelToken cancelToken,
  });
  Future<Unit> addOfferToCart({
    required String userId,
    required CartOfferModel cartOfferModel,
    required CancelToken cancelToken,
  });
  Future<CartProductModel?> checkCartProductExistence({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  });
  Future<CartOfferModel?> checkCartOfferExistence({
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  });
  Future<bool> checkProductExistence({
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<bool> checkOfferExistence({
    required OfferAddressHeadersModel offerAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Unit> increaseCartItemQuantity({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  });
}
