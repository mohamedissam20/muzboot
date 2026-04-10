import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

abstract class LikeAndDislikeRepositoryAbstraction {
  Future<Either<Failure, Unit>> like({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> unlike({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  });
}
