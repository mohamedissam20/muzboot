import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

class GetProductHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetProductHelper({required this.dio});

  Future<Either<Failure, ProductWithRealValues>> getProduct({
    required String? accessToken,
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productAddressHeadersModel.productPartition}/${ServerEndPoints.brandsCollection}/${productAddressHeadersModel.productBrand}/${ServerEndPoints.categoriesCollection}/${productAddressHeadersModel.productCategory}/${ServerEndPoints.productsCollection}/${productAddressHeadersModel.productId}",
        options: accessToken == null
            ? null
            : Options(
                headers: {"Authorization": 'Bearer $accessToken'},
              ),
        cancelToken: cancelToken,
      );

      final Map<String, dynamic> fields = result.data["fields"];

      return Right(
        ProductWithRealValues(
          productEntity: ProductModel.fromJson(
            fields.map(
              (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
            ),
          ),
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

