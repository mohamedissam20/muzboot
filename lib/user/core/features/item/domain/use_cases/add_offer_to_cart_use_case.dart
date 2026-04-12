import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';

import '../entities/offer_entities/cart_offer_entity.dart';
import '../../../../../../shared/failures/failure_abstract_class.dart';

class AddOfferToCartUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const AddOfferToCartUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String userId,
    required CartOfferEntity cartOfferEntity,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.addOfferToCart(
    accessToken: accessToken,
    userId: userId,
    cartOfferEntity: cartOfferEntity,
    cancelToken: cancelToken,
  );
}
