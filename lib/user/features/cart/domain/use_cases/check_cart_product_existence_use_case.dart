import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_product_entity.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class CheckCartProductExistenceUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
  const CheckCartProductExistenceUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, CartProductEntity?>> call({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.checkCartProductExistence(
    userId: userId,
    productId: productId,
    cancelToken: cancelToken,
  );
}
