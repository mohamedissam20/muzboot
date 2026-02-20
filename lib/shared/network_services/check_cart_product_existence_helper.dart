import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_model.dart';

import '../shared_entities_and_models/item/product/product_model.dart';
import 'firebase_helpers.dart';

class CheckCartProductExistenceHelper with FromFirestoreValueMixin{
  final Dio dio;
  const CheckCartProductExistenceHelper({required this.dio});

  Future<Either<Failure,CartProductModel?>> checkCartProductExistence({
    required String accessToken,
    required String userId,
    required String productId,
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
                  "fieldPath": "${CartProductModel.productAddressHeadersEndPoint}.${ProductModel.productIdEndPoint}"
                },
                "op": "EQUAL",
                "value": {
                  "stringValue": productId,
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

      return Right(CartProductModel.fromJson(normalMapValues));
    }on Exception catch (e){
      return Left(FailureMapper.fromException(e));
    }
  }
}