import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

import '../../../../core/failures/failure_abstract_class.dart';

class RemoveItemFromCartUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
  const RemoveItemFromCartUseCase({required this.repositoryAbstraction});
  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.removeItemFromCart(
    accessToken: accessToken,
    userId: userId,
    itemId: itemId,
    cancelToken: cancelToken,
  );
}
