import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

import '../../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';

abstract class SubmitOfferRepositoryAbstraction{
  Future<Either<Failure,List<String>>> getBrandOffersNames({required String? accessToken,required String partitionId,required String brandId,required CancelToken cancelToken,});
  Future<Either<Failure,Unit>> submitOffer({required String? accessToken,required OfferEntity offerEntity,required CancelToken cancelToken,});
}