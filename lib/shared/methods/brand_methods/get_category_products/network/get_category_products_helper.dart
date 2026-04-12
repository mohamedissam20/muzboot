import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class GetCategoryProductsHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetCategoryProductsHelper({required this.dio});

  Future<Either<Failure, ProductListAndLoadMoreEntity>> getCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}/$categoryId/${ServerEndPoints.productsCollection}",
        options: accessToken == null
            ? null
            : Options(
                headers: {"Authorization": 'Bearer $accessToken'},
              ),
        cancelToken: cancelToken,
      );

      List products = result.data["documents"] ?? [];
      int fetchCount = products.length >= 10 ? 10 : products.length;

      if (fetchCount == 0) {
        return Right(
          ProductListAndLoadMoreEntity(
            products: [],
            loadMoreButtonStatus: HideButton(),
          ),
        );
      }

      List<ProductWithRealValues> finalProducts = [];
      for (int i = 0; i < fetchCount; i++) {
        final product = products[i];
        final Map<String, dynamic> docFields = product['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        finalProducts.add(ProductWithRealValues(productEntity: ProductModel.fromJson(normalMapValues)));
      }

      final LoadMoreButtonStatus loadMoreButtonStatus =
          products.length > finalProducts.length ? ShowButton() : HideButton();

      return Right(
        ProductListAndLoadMoreEntity(
          products: finalProducts,
          loadMoreButtonStatus: loadMoreButtonStatus,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

