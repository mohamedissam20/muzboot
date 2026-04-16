import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';

import '../../../../shared/app_constants.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';
import '../../../core/services/remote/firebase_helpers.dart';
import '../../../core/services/remote/server_end_points.dart';
import '../../../core/features/item/data/models/offers_models/offer_model.dart';
import '../../../core/features/item/data/models/product_models/product_model.dart';
import '../../../core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import '../../../core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import '../../../core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import '../domain/entities/offer_list_and_load_more_entity.dart';
import '../domain/entities/product_list_and_load_more_entity.dart';

class BrandItemsHelper with FromFirestoreValueMixin {
  final Dio dio;

  const BrandItemsHelper({required this.dio});

  Future<Either<Failure, ProductListAndLoadMoreEntity>>
  loadMoreCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}/$categoryId/${ServerEndPoints.productsCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List products = result.data["documents"] ?? [];

      int remainingItems = products.length - categoryProductsListLength;
      int fetchCount = remainingItems >= 10 ? 10 : remainingItems;

      if (fetchCount == 0) {
        return Right(
          ProductListAndLoadMoreEntity(
            products: [],
            loadMoreButtonStatus: HideButton(),
          ),
        );
      }

      List<ProductWithRealValues> finalProducts = [];
      final int startValueIndex = categoryProductsListLength;
      final int endValueIndex = startValueIndex + fetchCount;
      for (int i = startValueIndex; i < endValueIndex; i++) {
        final product = products[i];
        final Map<String, dynamic> docFields = product['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        finalProducts.add(
          ProductWithRealValues(
            productEntity: ProductModel.fromJson(normalMapValues),
          ),
        );
      }

      final LoadMoreButtonStatus loadMoreButtonStatus =
          products.length > (finalProducts.length + categoryProductsListLength)
          ? ShowButton()
          : HideButton();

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

  Future<ProductModel> _fetchProduct({
    required String? accessToken,
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final Response result = await dio.get(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      options: accessToken == null
          ? null
          : Options(headers: {"Authorization": 'Bearer $accessToken'}),
      cancelToken: cancelToken,
    );

    final fields = result.data["fields"] as Map<String, dynamic>;
    return ProductModel.fromJson(
      fields.map((k, v) => MapEntry(k.toString(), fromFirestoreValue(v))),
    );
  }

  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.offersCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List documents = result.data["documents"] ?? [];

      int remainingItems = documents.length - brandOffersListLength;
      int fetchCount = remainingItems >= 10 ? 10 : remainingItems;

      if (fetchCount == 0) {
        return Right(
          OfferListAndLoadMoreEntity(
            offers: [],
            loadMoreButtonStatus: HideButton(),
          ),
        );
      }

      bool isThereAnyError = false;
      Failure? firstFailure;

      final int startValueIndex = brandOffersListLength;
      final int endValueIndex = startValueIndex + fetchCount;

      final List<OfferWithRealProductsValues?> hydratedOffers =
          await Future.wait(
            documents.sublist(startValueIndex, endValueIndex).map((doc) async {
              if (isThereAnyError) return null;

              try {
                final Map<String, dynamic> docFields = doc['fields'];
                final Map<String, dynamic> normalMapValues = docFields.map(
                  (String k, v) =>
                      MapEntry(k.toString(), fromFirestoreValue(v)),
                );
                final OfferModel offer = OfferModel.fromJson(normalMapValues);

                final List<OfferProductWithRealProductsValues?> realProducts =
                    await Future.wait(
                      offer.offerProducts.map((op) async {
                        if (isThereAnyError) return null;

                        try {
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
                        } on Exception catch (e) {
                          final failure = FailureMapper.fromException(e);
                          isThereAnyError = true;
                          firstFailure ??= failure;
                          return null;
                        }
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
              } on Exception catch (e) {
                isThereAnyError = true;
                firstFailure ??= FailureMapper.fromException(e);
                return null;
              }
            }),
          );

      if (isThereAnyError) return Left(firstFailure!);

      final finalOffers = hydratedOffers
          .whereType<OfferWithRealProductsValues>()
          .toList();

      final LoadMoreButtonStatus loadMoreButtonStatus =
          documents.length > (finalOffers.length + brandOffersListLength)
          ? ShowButton()
          : HideButton();

      return Right(
        OfferListAndLoadMoreEntity(
          offers: finalOffers,
          loadMoreButtonStatus: loadMoreButtonStatus,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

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
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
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
        finalProducts.add(
          ProductWithRealValues(
            productEntity: ProductModel.fromJson(normalMapValues),
          ),
        );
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

  Future<Either<Failure, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.offersCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List documents = result.data["documents"] ?? [];
      int fetchCount = documents.length >= 10 ? 10 : documents.length;

      if (fetchCount == 0) {
        return Right(
          OfferListAndLoadMoreEntity(
            offers: [],
            loadMoreButtonStatus: HideButton(),
          ),
        );
      }

      bool isThereAnyError = false;
      Failure? firstFailure;

      final List<OfferWithRealProductsValues?> hydratedOffers =
          await Future.wait(
            documents.take(fetchCount).map((doc) async {
              if (isThereAnyError) return null;

              try {
                final Map<String, dynamic> docFields = doc['fields'];
                final Map<String, dynamic> normalMapValues = docFields.map(
                  (String k, v) =>
                      MapEntry(k.toString(), fromFirestoreValue(v)),
                );
                final OfferModel offer = OfferModel.fromJson(normalMapValues);

                final List<OfferProductWithRealProductsValues?> realProducts =
                    await Future.wait(
                      offer.offerProducts.map((op) async {
                        if (isThereAnyError) return null;

                        try {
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
                        } on Exception catch (e) {
                          final failure = FailureMapper.fromException(e);
                          isThereAnyError = true;
                          firstFailure ??= failure;
                          return null;
                        }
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
              } on Exception catch (e) {
                isThereAnyError = true;
                firstFailure ??= FailureMapper.fromException(e);
                return null;
              }
            }),
          );

      if (isThereAnyError) return Left(firstFailure!);

      final finalOffers = hydratedOffers
          .whereType<OfferWithRealProductsValues>()
          .toList();

      final LoadMoreButtonStatus loadMoreButtonStatus =
          documents.length > finalOffers.length ? ShowButton() : HideButton();

      return Right(
        OfferListAndLoadMoreEntity(
          offers: finalOffers,
          loadMoreButtonStatus: loadMoreButtonStatus,
        ),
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
