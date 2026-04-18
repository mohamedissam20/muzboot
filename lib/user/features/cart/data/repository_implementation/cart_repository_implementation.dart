import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

import '../../../../core/failures/failure_mapper.dart';

class CartRepositoryImplementation implements CartRepositoryAbstraction {
  final CartRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const CartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, List<CartItemWithRealValuesAbstractClass>>>
  getCartItems({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<CartItemWithRealValuesAbstractClass> result =
          await remoteDataSourceAbstraction.getCartItems(
            accessToken: accessToken,
            userId: userId,
            cancelToken: cancelToken,
          );

      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeItemFromCart({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    try {
      await remoteDataSourceAbstraction.removeItemFromCart(
        accessToken: accessToken,
        userId: userId,
        itemId: itemId,
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
