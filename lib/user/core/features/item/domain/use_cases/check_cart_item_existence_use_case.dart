import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';

import '../repository_abstraction/add_to_cart_repository_abstraction.dart';

class CheckCartItemExistenceUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const CheckCartItemExistenceUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, CartItem?>> call({
    required String userId,
    required String itemId,
    required bool isOffer,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.checkCartItemExistence(
    userId: userId,
    itemId: itemId,
    isOffer: isOffer,
    cancelToken: cancelToken,
  );
}
