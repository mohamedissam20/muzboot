import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../../shared/failures/failure_abstract_class.dart';
import '../repository_abstraction/add_to_cart_repository_abstraction.dart';

class IncreaseCartItemQuantityUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const IncreaseCartItemQuantityUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.increaseCartItemQuantity(
    cartId: cartId,
    totalQuantity: totalQuantity,
    userId: userId,
    cancelToken: cancelToken,
  );
}
