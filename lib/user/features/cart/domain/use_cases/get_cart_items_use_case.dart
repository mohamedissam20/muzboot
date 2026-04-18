import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class GetCartItemsUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
  const GetCartItemsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List<CartItemWithRealValuesAbstractClass>>> call({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.getCartItems(
    accessToken: accessToken,
    userId: userId,
    cancelToken: cancelToken,
  );
}
