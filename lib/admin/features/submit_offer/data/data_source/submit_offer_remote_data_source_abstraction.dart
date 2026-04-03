import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';

abstract class SubmitOfferRemoteDataSourceAbstraction {
  Future<Unit> submitOffer({
    required String? accessToken,
    required OfferModel offerModel,
    required CancelToken cancelToken,
  });
}
