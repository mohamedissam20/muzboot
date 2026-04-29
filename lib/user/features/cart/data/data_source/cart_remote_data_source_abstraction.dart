import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';

abstract class CartRemoteDataSourceAbstraction {
  Future<Either<AppError, List<CartItemWithRealValuesAbstractClass>>> getCartItems({
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Unit>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
