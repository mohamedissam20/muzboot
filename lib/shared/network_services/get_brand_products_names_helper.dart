import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/item/product/product_model.dart';

class GetBrandProductsNamesHelper with FromFirestoreValueMixin{
  final Dio dio;
  const GetBrandProductsNamesHelper({required this.dio});

  Future<Either<Failure,List<String>>> getBrandProductsNames({required String? accessToken,required String partitionId,required String brandId,required CancelToken cancelToken})
  async{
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
                      "field": {"fieldPath": ProductModel.productPartitionEndPoint},
                      "op": "EQUAL",
                      "value": {"stringValue": partitionId}
                    }
                  },
                  {
                    "fieldFilter": {
                      "field": {"fieldPath": ProductModel.productBrandEndPoint},
                      "op": "EQUAL",
                      "value": {"stringValue": brandId}
                    }
                  }
                ]
              }
            },
            "orderBy": [
              {
                "field": {"fieldPath": ProductModel.productNameEndPoint},
                "direction": "ASCENDING"
              }
            ],
            "select": {
              "fields": [
                {"fieldPath": ProductModel.productNameEndPoint}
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
        final v = fields[ProductModel.productNameEndPoint];
        return fromFirestoreValue(v).toString();
      }).toList();
      return Right(finalNames);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}