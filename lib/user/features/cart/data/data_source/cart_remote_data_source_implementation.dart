import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/cart/network/cart_helper.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';

class CartRemoteDataSourceImplementation
    implements CartRemoteDataSourceAbstraction {
  final CartHelper cartHelper;
  const CartRemoteDataSourceImplementation({required this.cartHelper});

  @override
  Future<List<CartItemWithRealValuesAbstractClass>> getCartItems({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<CartItemWithRealValuesAbstractClass>> result =
        await cartHelper.getCartItems(
          accessToken: accessToken,
          userId: userId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<CartItemWithRealValuesAbstractClass> cartItems) => cartItems,
    );
  }

  @override
  Future<Unit> removeItemFromCart({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await cartHelper.removeItemFromCart(
      accessToken: accessToken,
      userId: userId,
      itemId: itemId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
