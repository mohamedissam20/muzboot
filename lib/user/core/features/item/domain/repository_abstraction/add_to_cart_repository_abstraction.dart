import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';

import '../entities/offer_entities/cart_offer_entity.dart';
import '../entities/product_entities/cart_product_entity.dart';

abstract class AddToCartRepositoryAbstraction {
  Future<Either<AppError, Unit>> addProductToCart({
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Unit>> addOfferToCart({
    required String userId,
    required CartOfferEntity cartOfferEntity,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, CartItem?>> checkCartItemExistence({
    required String userId,
    required String itemId,
    required bool isOffer,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, bool>> checkProductExistence({
    required ProductAddressHeadersEntity productAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, bool>> checkOfferExistence({
    required OfferAddressHeadersEntity offerAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Unit>> increaseCartItemQuantity({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  });
}
