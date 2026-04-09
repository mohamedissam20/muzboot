import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared_entities_and_models/cart/offer/cart_offer_entity.dart';
import '../reposetory_abstraction/add_to_cart_repository_abstraction.dart';

class CheckCartOfferExistenceUseCase {
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const CheckCartOfferExistenceUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, CartOfferEntity?>> call({
    required String accessToken,
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.checkCartOfferExistence(
    accessToken: accessToken,
    userId: userId,
    offerId: offerId,
    cancelToken: cancelToken,
  );
}
