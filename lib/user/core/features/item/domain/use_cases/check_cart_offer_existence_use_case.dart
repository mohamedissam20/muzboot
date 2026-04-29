import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../entities/offer_entities/cart_offer_entity.dart';
import '../repository_abstraction/add_to_cart_repository_abstraction.dart';

class CheckCartOfferExistenceUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const CheckCartOfferExistenceUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, CartOfferEntity?>> call({
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.checkCartOfferExistence(
    userId: userId,
    offerId: offerId,
    cancelToken: cancelToken,
  );
}
