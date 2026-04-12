import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import 'firebase_helpers.dart';

class GetBrandOffersNamesHelper with FromFirestoreValueMixin{
  final Dio dio;
  const GetBrandOffersNamesHelper({required this.dio});

  Future<Either<Failure,List<String>>> getBrandOffersNames({required String? accessToken,required String partitionId,required String brandId,required CancelToken cancelToken})
  async {
    try{
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints
            .projectId}/databases/(default)/documents:runQuery",
        options: accessToken == null ? null : Options(
          headers: {
            "Authorization" : 'Bearer $accessToken'
          },
        ),
        cancelToken: cancelToken,
        data: {
          "structuredQuery": {
            "from": [
              {
                "collectionId": ServerEndPoints.offersCollection,
                "allDescendants": true
              }
            ],
            "where": {
              "compositeFilter": {
                "op": "AND",
                "filters": [
                  {
                    "fieldFilter": {
                      "field": {"fieldPath": OfferModel.offerPartitionEndPoint},
                      "op": "EQUAL",
                      "value": {"stringValue": partitionId}
                    }
                  },
                  {
                    "fieldFilter": {
                      "field": {"fieldPath": OfferModel.offerBrandEndPoint},
                      "op": "EQUAL",
                      "value": {"stringValue": brandId}
                    }
                  }
                ]
              }
            },
            "orderBy": [
              {
                "field": {"fieldPath": OfferModel.offerNameEndPoint},
                "direction": "ASCENDING"
              }
            ],
            "select": {
              "fields": [
                {"fieldPath": OfferModel.offerNameEndPoint}
              ]
            }
          }
        },
      );

      final List<dynamic> rows =
      (result.data is List) ? (result.data as List<dynamic>) : <dynamic>[];

      final List<String> finalNames = rows
          .where((e) => e is Map && e["document"] != null)
          .map<String>((e) {
        final doc = e["document"] as Map<String, dynamic>;
        final fields = (doc["fields"] ?? {}) as Map<String, dynamic>;
        final v = fields[OfferModel.offerNameEndPoint];
        return fromFirestoreValue(v).toString();
      }).toList();
      return Right(finalNames);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}