import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../repository_abstraction/add_to_cart_repository_abstraction.dart';

class IncreaseCartProductQuantityUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const IncreaseCartProductQuantityUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.increaseCartProductQuantity(
    cartId: cartId,
    totalQuantity: totalQuantity,
    userId: userId,
    cancelToken: cancelToken,
  );
}
