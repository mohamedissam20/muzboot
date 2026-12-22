import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../user/features/brands/data/models/brand_model.dart';
import '../../user/features/home/data/models/partition_model.dart';

class GetPartitionBrandsEmailsHelper {
  final DioHelper dioHelper;
  const GetPartitionBrandsEmailsHelper({required this.dioHelper});

  Future<Either<Failure, List<String>>> getPartitionBrandsEmails({
    required String partitionId,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      cancelToken: cancelToken,
      jwt: JwtType.non,
      data: {
        "structuredQuery": {
          "from": [
            {
              "collectionId": ServerEndPoints.brandsCollection,
              "allDescendants": true,
            },
          ],
          "where": {
            "compositeFilter": {
              "op": "AND",
              "filters": [
                {
                  "fieldFilter": {
                    "field": {
                      "fieldPath":
                          "${BrandModel.brandPartitionEndPoint}.${PartitionModel.partitionIdEndPoint}",
                    },
                    "op": "EQUAL",
                    "value": {"stringValue": partitionId},
                  },
                },
              ],
            },
          },
          "orderBy": [
            {
              "field": {"fieldPath": BrandModel.brandEmailEndPoint},
              "direction": "ASCENDING",
            },
          ],
          "select": {
            "fields": [
              {"fieldPath": BrandModel.brandEmailEndPoint},
            ],
          },
        },
      },
    );

    return result.fold((failure) => Left(failure), (response) {
      final List<dynamic> rows = (response.data is List)
          ? (response.data as List<dynamic>)
          : <dynamic>[];

      final List<String> finalEmails = rows
          .where((e) => e is Map && e["document"] != null)
          .map<String>((e) {
            final doc = e["document"] as Map<String, dynamic>;
            final fields = (doc["fields"] ?? {}) as Map<String, dynamic>;
            final v = fields[BrandModel.brandEmailEndPoint];
            return FirestoreMapper.fromFirestoreValue(v).toString();
          })
          .toList();
      return Right(finalEmails);
    });
  }
}
