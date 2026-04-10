import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_model.dart';

import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';

class GetBrandsHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetBrandsHelper({required this.dio});

  Future<Either<Failure, List<BrandModel>>> getBrands({
    required String? accessToken,
    required String partitionId,
    required CancelToken cancelToken,
  }) async {
    try {
      print(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}",
      );

      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List brands = result.data["documents"] ?? [];

      print(brands);

      List<BrandModel> finalBrands = brands.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        return BrandModel.fromJson(normalMapValues);
      }).toList();

      return Right(finalBrands);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
