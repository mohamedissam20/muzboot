import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/brand/brand_model.dart';
import '../shared_entities_and_models/partition/partition_model.dart';
import 'firebase_helpers.dart';

class GetPartitionBrandsEmailsHelper with FromFirestoreValueMixin{
  final Dio dio;
  const GetPartitionBrandsEmailsHelper({required this.dio});

  Future<Either<Failure, List<String>>> getPartitionBrandsEmails({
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
                "field": {"fieldPath": BrandModel.brandEmailEndPoint},
                "direction": "ASCENDING"
              }
            ],
            "select": {
              "fields": [
                {"fieldPath": BrandModel.brandEmailEndPoint}
              ]
            }
          }
        },
      );

      final List<dynamic> rows =
      (result.data is List) ? (result.data as List<dynamic>) : <dynamic>[];

      final List<String> finalEmails = rows
          .where((e) => e is Map && e["document"] != null)
          .map<String>((e) {
        final doc = e["document"] as Map<String, dynamic>;
        final fields = (doc["fields"] ?? {}) as Map<String, dynamic>;
        final v = fields[BrandModel.brandEmailEndPoint];
        return fromFirestoreValue(v).toString();
      }).toList();
      return Right(finalEmails);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}