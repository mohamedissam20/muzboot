import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';

class GetPartitionBrandsNamesHelper {
  final DioHelper dioHelper;
  const GetPartitionBrandsNamesHelper({required this.dioHelper});

  Future<Either<AppError, List<String>>> getPartitionBrandsNames({
    required String partitionId,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      cancelToken: cancelToken,
      accessToken: NoAccessToken(),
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
              "field": {"fieldPath": BrandModel.brandNameEndPoint},
              "direction": "ASCENDING",
            },
          ],
          "select": {
            "fields": [
              {"fieldPath": BrandModel.brandNameEndPoint},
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
            final v = fields[BrandModel.brandNameEndPoint];
            return FirestoreMapper.fromFirestoreValue(v).toString();
          })
          .toList();
      return Right(finalNames);
    });
  }
}
