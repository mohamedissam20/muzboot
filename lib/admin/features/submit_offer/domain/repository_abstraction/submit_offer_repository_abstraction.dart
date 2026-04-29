import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';

import '../../../../../user/core/features/item/domain/entities/offer_entities/offer_entity.dart';

abstract class SubmitOfferRepositoryAbstraction {
  Future<Either<AppError, Unit>> submitOffer({
    required String? accessToken,
    required OfferEntity offerEntity,
    required CancelToken cancelToken,
  });
}
