import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/brand/brand_model.dart';
import '../shared_entities_and_models/partition/partition_model.dart';
import 'firebase_helpers.dart';

class GetPartitionBrandsPhonesHelper with FromFirestoreValueMixin{
  final Dio dio;
  const GetPartitionBrandsPhonesHelper({required this.dio});

  Future<Either<Failure, List<String>>> getPartitionBrandsPhones({
    required String partitionId,
    required CancelToken cancelToken,
  })  async {
    try{
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints
            .projectId}/databases/(default)/documents:runQuery",
        cancelToken: cancelToken,
        data: {
          "structuredQuery": {
            "from": [
              {
                "collectionId": ServerEndPoints.brandsCollection,
                "allDescendants": true
              }
            ],
            "where": {
              "compositeFilter": {
                "op": "AND",
                "filters": [
                  {
                    "fieldFilter": {
                      "field": {"fieldPath": "${BrandModel.brandPartitionEndPoint}.${PartitionModel.partitionIdEndPoint}"},
                      "op": "EQUAL",
                      "value": {"stringValue": partitionId}
                    }
                  },
                ]
              }
            },
            "orderBy": [
              {
                "field": {"fieldPath": BrandModel.brandPhoneEndPoint},
                "direction": "ASCENDING"
              }
            ],
            "select": {
              "fields": [
                {"fieldPath": BrandModel.brandPhoneEndPoint}
              ]
            }
          }
        },
      );

      final List<dynamic> rows =
      (result.data is List) ? (result.data as List<dynamic>) : <dynamic>[];

      final List<String> finalPhones = rows
          .where((e) => e is Map && e["document"] != null)
          .map<String>((e) {
        final doc = e["document"] as Map<String, dynamic>;
        final fields = (doc["fields"] ?? {}) as Map<String, dynamic>;
        final v = fields[BrandModel.brandPhoneEndPoint];
        return fromFirestoreValue(v).toString();
      }).toList();
      return Right(finalPhones);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}