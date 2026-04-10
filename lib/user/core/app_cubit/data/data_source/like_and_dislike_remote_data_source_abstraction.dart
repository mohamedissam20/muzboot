import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

abstract class LikeAndDislikeRemoteDataSourceAbstraction {
  Future<Unit> like({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  });
  Future<Unit> unlike({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  });
}
