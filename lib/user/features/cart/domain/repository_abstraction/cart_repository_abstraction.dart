import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';

abstract class CartRepositoryAbstraction {
  Future<Either<Failure, List<CartItemWithRealValuesAbstractClass>>>
  getCartItems({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> removeItemFromCart({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
