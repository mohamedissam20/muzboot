import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';

class GetCategoriesHelper with FromFirestoreValueMixin {
  final Dio dio;

  GetCategoriesHelper({required this.dio});

  Future<Either<Failure, List<String>>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}",
        options: accessToken == null ? null : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );
      List categories = result.data["documents"] ?? [];
      List<String> finalCategories = categories.map((category) {
        final Map<String, dynamic> docFields = category['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map((String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)));
        return normalMapValues[ProductModel.productCategoryEndPoint].toString();
      }).toList();

      return Right(finalCategories);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
