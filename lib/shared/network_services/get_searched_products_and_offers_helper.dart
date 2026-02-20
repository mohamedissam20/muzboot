import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/item/offer/offer_model.dart';
import '../shared_entities_and_models/item/product/product_model.dart';

class GetSearchedProductsAndOffersHelper with FromFirestoreValueMixin{
  final Dio dio;
  GetSearchedProductsAndOffersHelper({required this.dio});

  // ================= PRODUCTS (collectionGroup) =================

  Future<List<ProductModel>> _searchProducts({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  })
  async {
    final Response result = await dio.post(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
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
              "collectionId": ServerEndPoints.productsCollection,
              "allDescendants": true
            }
          ],
          "where": {
            "compositeFilter": {
              "op": "AND",
              "filters": [
                {
                  "fieldFilter": {
                    "field": {
                      "fieldPath": ProductModel.productNameEndPoint
                    },
                    "op": "GREATER_THAN_OR_EQUAL",
                    "value": {"stringValue": searchText}
                  }
                },
                {
                  "fieldFilter": {
                    "field": {
                      "fieldPath": ProductModel.productNameEndPoint
                    },
                    "op": "LESS_THAN_OR_EQUAL",
                    "value": {"stringValue": "$searchText\uf8ff"}
                  }
                }
              ]
            }
          },
          "orderBy": [
            {
              "field": {
                "fieldPath": ProductModel.productNameEndPoint
              },
              "direction": "ASCENDING"
            }
          ]
        }
      },
    );

    return result.data
        .where((e) => e["document"] != null)
        .map<ProductModel>((e) {
      final fields =
      e["document"]["fields"] as Map<String, dynamic>;
      return ProductModel.fromJson(
        fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
      );
    })
        .toList();
  }

  // ================= OFFERS =================

  Future<List<OfferModel>> _searchOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  })
  async {
    final Response result = await dio.post(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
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
                    "field": {
                      "fieldPath": OfferModel.offerNameEndPoint
                    },
                    "op": "GREATER_THAN_OR_EQUAL",
                    "value": {"stringValue": searchText}
                  }
                },
                {
                  "fieldFilter": {
                    "field": {
                      "fieldPath": OfferModel.offerNameEndPoint
                    },
                    "op": "LESS_THAN_OR_EQUAL",
                    "value": {"stringValue": "$searchText\uf8ff"}
                  }
                }
              ]
            }
          },
          "orderBy": [
            {
              "field": {
                "fieldPath": OfferModel.offerNameEndPoint
              },
              "direction": "ASCENDING"
            }
          ]
        }
      },
    );

    return result.data
        .where((e) => e["document"] != null)
        .map<OfferModel>((e) {
      final fields =
      e["document"]["fields"] as Map<String, dynamic>;
      return OfferModel.fromJson(
        fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
      );
    })
        .toList();
  }

  // ================= PUBLIC SEARCH =================

  Future<Either<Failure, List<OfferOrProductAbstractClass>>> search({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
    required bool isUserApp,
  })
  async {
    try {
      final results = await Future.wait([
        _searchProducts(
          accessToken: accessToken,
          searchText: searchText,
          cancelToken: cancelToken,
        ),
        if(isUserApp == true) _searchOffers(
          accessToken: accessToken,
          searchText: searchText,
          cancelToken: cancelToken,
        ),
      ]);

      if (cancelToken.isCancelled) return const Right([]);

      final all = <OfferOrProductAbstractClass>[
        ...results[0] as List<ProductModel>,
        if(isUserApp == true)...results[1] as List<OfferModel>,
      ];

      return Right(all);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
