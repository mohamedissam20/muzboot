import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_product_entity.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class AddProductToCartUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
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
