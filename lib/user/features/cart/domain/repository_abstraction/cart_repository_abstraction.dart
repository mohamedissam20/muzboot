import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';

import '../entities/cart_product_entity.dart';

abstract class CartRepositoryAbstraction {
  Future<Either<Failure, List>> getCartProducts({
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> addProductToCart({
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, CartProductEntity?>> checkCartProductExistence({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, bool>> checkProductExistence({
    required ProductAddressHeadersEntity productAddressHeaders,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> increaseCartProductQuantity({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  });
}
