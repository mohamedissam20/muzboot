import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';

import '../entities/product_entities/cart_product_entity.dart';

class AddProductToCartUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const AddProductToCartUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.addProductToCart(
    userId: userId,
    cartProductEntity: cartProductEntity,
    cancelToken: cancelToken,
  );
}
