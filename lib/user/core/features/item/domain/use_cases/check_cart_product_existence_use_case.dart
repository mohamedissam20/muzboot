import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';

class CheckCartProductExistenceUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const CheckCartProductExistenceUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, CartProductEntity?>> call({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.checkCartProductExistence(
    userId: userId,
    productId: productId,
    cancelToken: cancelToken,
  );
}
