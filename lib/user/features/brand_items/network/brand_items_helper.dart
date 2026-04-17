import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';

import '../../../../shared/app_constants.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';
import '../../../core/services/remote/server_end_points.dart';
import '../../../core/features/item/data/models/offers_models/offer_model.dart';
import '../../../core/features/item/data/models/product_models/product_model.dart';
import '../../../core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import '../../../core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import '../../../core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import '../domain/entities/offer_list_and_load_more_entity.dart';
import '../domain/entities/product_list_and_load_more_entity.dart';

class BrandItemsHelper {
  final DioHelper dioHelper;

  const BrandItemsHelper({required this.dioHelper});

  Future<Either<Failure, ProductListAndLoadMoreEntity>> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) async {}

  Future<Either<Failure, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Either<Failure, Response> result = await dioHelper.get(
        url:
            "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.offersCollection}",
        accessToken: UserAccessToken(),
        cancelToken: cancelToken,
      );

      return result.fold(
        (Failure failure) => throw FailureMapper.toException(failure),
        (Response response) async {
          List documents = response.data["documents"] ?? [];
          int fetchCount = documents.length >= 10 ? 10 : documents.length;

          if (fetchCount == 0) {
            return Right(
              OfferListAndLoadMoreEntity(
                offers: [],
                loadMoreButtonStatus: HideButton(),
              ),
            );
          }

          final List<OfferWithRealProductsValues?> hydratedOffers =
              await Future.wait(
                documents.take(fetchCount).map((doc) async {
                  final Map<String, dynamic> docFields = doc['fields'];
                  final Map<String, dynamic> normalMapValues = docFields.map(
                    (String k, v) =>
                        MapEntry(k.toString(), dioHelper.fromFirestoreValue(v)),
                  );
                  final OfferModel offer = OfferModel.fromJson(normalMapValues);

                  final List<OfferProductWithRealProductsValues?> realProducts =
                      await Future.wait(
                        offer.offerProducts.map((op) async {
                          final ProductModel product = await _fetchProduct(
                            accessToken: accessToken,
                            partition:
                                op.productAddressHeadersEntity.productPartition,
                            brand: op.productAddressHeadersEntity.productBrand,
                            category:
                                op.productAddressHeadersEntity.productCategory,
                            productId: op.productAddressHeadersEntity.productId,
                            cancelToken: cancelToken,
                          );

                          return OfferProductWithRealProductsValues(
                            offerProduct: product.copyWith(
                              productSpecifies: op.productSpecifies,
                              productAdditions: op.productAdditions,
                            ),
                            offerProductOfferPieces: op.offerProductOfferPieces,
                          );
                        }),
                      );

                  if (isThereAnyError) return null;

                  final cleanedProducts = realProducts
                      .whereType<OfferProductWithRealProductsValues>()
                      .toList();

                  return OfferWithRealProductsValues(
                    offerId: offer.offerId!,
                    offerProducts: cleanedProducts,
                    offerName: offer.offerName,
                    offerDescription: offer.offerDescription,
                    offerNewPrice: offer.offerNewPrice,
                    offerExpirationDate: offer.offerExpirationDate,
                    offerMaxPieces: offer.offerMaxPieces,
                    offerPartition: offer.offerPartition,
                    offerBrand: offer.offerBrand,
                    offerFullStars: offer.offerFullStars,
                    offerHalfStars: offer.offerHalfStars,
                    offerEmptyStars: offer.offerEmptyStars,
                  );
                }),
              );

          if (isThereAnyError) return Left(firstFailure!);

          final finalOffers = hydratedOffers
              .whereType<OfferWithRealProductsValues>()
              .toList();

          final LoadMoreButtonStatus loadMoreButtonStatus =
              documents.length > finalOffers.length
              ? ShowButton()
              : HideButton();

          return Right(
            OfferListAndLoadMoreEntity(
              offers: finalOffers,
              loadMoreButtonStatus: loadMoreButtonStatus,
            ),
          );
        },
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, List<CategoryModel>>> getCategories({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );
      List categories = result.data["documents"] ?? [];
      List<CategoryModel> finalCategories = categories.map((category) {
        final Map<String, dynamic> docFields = category['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        return CategoryModel.fromJson(
          normalMapValues[ProductModel.productCategoryEndPoint],
        );
      }).toList();

      return Right(finalCategories);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
