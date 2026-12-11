import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> getCartProducts({
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> addProductToCart({
    required String userId,
    required Map<String, dynamic> data,
    required String cartProductId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> checkCartProductExistence({
    required String userId,
    required String productId,
    required String productFieldPath,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> checkProductExistence({
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> increaseCartProductQuantity({
    required String cartId,
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  });
}
