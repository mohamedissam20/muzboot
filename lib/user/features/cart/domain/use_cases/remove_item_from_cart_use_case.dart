import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';


class RemoveItemFromCartUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
  const RemoveItemFromCartUseCase({required this.repositoryAbstraction});
  Future<Either<AppError, Unit>> call({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.removeItemFromCart(
    userId: userId,
    itemId: itemId,
    cancelToken: cancelToken,
  );
}
