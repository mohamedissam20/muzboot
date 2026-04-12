import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';

class CheckCartProductExistenceUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const CheckCartProductExistenceUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, CartProductEntity?>> call({
    required String accessToken,
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.checkCartProductExistence(
    accessToken: accessToken,
    userId: userId,
    productId: productId,
    cancelToken: cancelToken,
  );
}
