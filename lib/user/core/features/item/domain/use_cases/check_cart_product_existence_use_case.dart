import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../entities/product_entities/cart_product_entity.dart';
import '../repository_abstraction/add_to_cart_repository_abstraction.dart';

class CheckCartProductExistenceUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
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
