import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/reposetory_abstraction/add_to_cart_repository_abstraction.dart';

import '../../../../shared_entities_and_models/cart/product/cart_product_entity.dart';
import '../../../../../../shared/failures/failure_abstract_class.dart';

class AddProductToCartUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const AddProductToCartUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.addProductToCart(
    accessToken: accessToken,
    userId: userId,
    cartProductEntity: cartProductEntity,
    cancelToken: cancelToken,
  );
}
