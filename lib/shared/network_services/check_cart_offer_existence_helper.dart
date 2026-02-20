import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../../user/core/shared_entities_and_models/user/cart/offer/cart_offer_model.dart';
import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/item/offer/offer_model.dart';
import 'firebase_helpers.dart';

class CheckCartOfferExistenceHelper with FromFirestoreValueMixin{
  final Dio dio;
  const CheckCartOfferExistenceHelper({required this.dio});

  Future<Either<Failure,CartOfferModel?>> checkCartOfferExistence({
    required String accessToken,
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  })
  async {
    try{
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.
        projectId}/databases/(default)/documents:runQuery",
        options: Options(
          headers: {
            "Authorization" : 'Bearer $accessToken'
          },
        ),
        cancelToken: cancelToken,
        data: {
          "structuredQuery": {
            "from": [
              {
                "collectionId": ServerEndPoints.cartCollection,
                "allDescendants": true
              }
            ],
            "where": {
              "fieldFilter": {
                "field": {
                  "fieldPath": "${CartOfferModel.offerAddressHeadersEndPoint}.${OfferModel.offerIdEndPoint}"
                },
                "op": "EQUAL",
                "value": {
                  "stringValue": offerId,
                }
              }
            },
            "limit": 1
          }
        },
      );

      final List data = result.data as List;

      if (data.isEmpty) return Right(null);

      final doc = data.first['document'];
      if (doc == null) return Right(null);

      final Map<String, dynamic> fields = doc['fields'];

      final normalMapValues = fields.map((k, v) => MapEntry(k, fromFirestoreValue(v)));

      return Right(CartOfferModel.fromJson(normalMapValues));
    }on Exception catch (e){
      return Left(FailureMapper.fromException(e));
    }
  }
}