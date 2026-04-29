import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class GetCartItemsUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
  const GetCartItemsUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, List<CartItemWithRealValuesAbstractClass>>> call({
    required String userId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.getCartItems(
    userId: userId,
    cancelToken: cancelToken,
  );
}
