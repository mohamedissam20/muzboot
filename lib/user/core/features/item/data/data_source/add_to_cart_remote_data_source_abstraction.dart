import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';

abstract class AddToCartRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> addItemToCart({
    required String userId,
    required Map<String, dynamic> data,
    required String cartItemId,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> checkCartItemExistence({
    required String userId,
    required String itemId,
    required String itemFieldPath,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> checkProductExistence({
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> checkOfferExistence({
    required OfferAddressHeadersModel offerAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> increaseCartItemQuantity({
    required String cartId,
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  });
}
