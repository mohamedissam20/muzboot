import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class CartRepositoryImplementation implements CartRepositoryAbstraction {
  final CartRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const CartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, List<CartItemWithRealValuesAbstractClass>>>
  getCartItems({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.getCartItems(
      userId: userId,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Unit>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.removeItemFromCart(
      userId: userId,
      itemId: itemId,
      cancelToken: cancelToken,
    );
  }
}
