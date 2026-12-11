import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class IncreaseCartProductQuantityUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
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
