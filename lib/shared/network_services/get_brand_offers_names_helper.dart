import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

class GetBrandOffersNamesHelper {
  final DioHelper dioHelper;
  const GetBrandOffersNamesHelper({required this.dioHelper});

  Future<Either<AppError, List<String>>> getBrandOffersNames({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      accessToken: SpecialAccessToken(accessToken!),
      cancelToken: cancelToken,
      data: {
        "structuredQuery": {
          "from": [
            {
              "collectionId": ServerEndPoints.offersCollection,
              "allDescendants": true,
            },
          ],
          "where": {
            "compositeFilter": {
              "op": "AND",
              "filters": [
                {
                  "fieldFilter": {
                    "field": {"fieldPath": OfferModel.offerPartitionEndPoint},
                    "op": "EQUAL",
                    "value": {"stringValue": partitionId},
                  },
                },
                {
                  "fieldFilter": {
                    "field": {"fieldPath": OfferModel.offerBrandEndPoint},
                    "op": "EQUAL",
                    "value": {"stringValue": brandId},
                  },
                },
              ],
            },
          },
          "orderBy": [
            {
              "field": {"fieldPath": OfferModel.offerNameEndPoint},
              "direction": "ASCENDING",
            },
          ],
          "select": {
            "fields": [
              {"fieldPath": OfferModel.offerNameEndPoint},
            ],
          },
        },
      },
    );

    return result.fold((failure) => Left(failure), (response) {
      final List<dynamic> rows = (response.data is List)
          ? (response.data as List<dynamic>)
          : <dynamic>[];

      final List<String> finalNames = rows
          .where((e) => e is Map && e["document"] != null)
          .map<String>((e) {
            final doc = e["document"] as Map<String, dynamic>;
            final fields = (doc["fields"] ?? {}) as Map<String, dynamic>;
            final v = fields[OfferModel.offerNameEndPoint];
            return FirestoreMapper.fromFirestoreValue(v).toString();
          })
          .toList();
      return Right(finalNames);
    });
  }
}
