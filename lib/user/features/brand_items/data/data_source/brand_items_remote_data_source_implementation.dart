import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failures.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/brand_items/data/data_source/brand_items_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../domain/entities/offer_list_and_load_more_entity.dart';
import '../../domain/entities/product_list_and_load_more_entity.dart';

class BrandItemsRemoteDataSourceImplementation
    extends BrandItemsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  BrandItemsRemoteDataSourceImplementation({required this.dioHelper});

  Future<ProductModel?> _fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) {
        if (failure.isRetryable) {
          throw FailureMapper.toException(failure);
        }
        return null;
      },
      (Response response) {
        final fields = response.data["fields"] as Map<String, dynamic>;
        return ProductModel.fromJson(
          fields.map(
            (k, v) => MapEntry(k.toString(), dioHelper.fromFirestoreValue(v)),
          ),
        );
      },
    );
  }

  @override
  Future<ProductListAndLoadMoreEntity> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}/$categoryId/${ServerEndPoints.productsCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) {
        List products = response.data["documents"] ?? [];

        int remainingItems = products.length - categoryProductsListLength;
        int fetchCount = remainingItems >= 10 ? 10 : remainingItems;

        if (fetchCount == 0) {
          return ProductListAndLoadMoreEntity(
            products: [],
            loadMoreButtonStatus: HideButton(),
          );
        }

        List<ProductWithRealValues> finalProducts = [];
        final int startValueIndex = categoryProductsListLength;
        final int endValueIndex = startValueIndex + fetchCount;
        for (int i = startValueIndex; i < endValueIndex; i++) {
          final product = products[i];
          final Map<String, dynamic> docFields = product['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), dioHelper.fromFirestoreValue(v)),
          );
          finalProducts.add(
            ProductWithRealValues(
              productEntity: ProductModel.fromJson(normalMapValues),
            ),
          );
        }

        final LoadMoreButtonStatus loadMoreButtonStatus =
            products.length >
                (finalProducts.length + categoryProductsListLength)
            ? ShowButton()
            : HideButton();

        return ProductListAndLoadMoreEntity(
          products: finalProducts,
          loadMoreButtonStatus: loadMoreButtonStatus,
        );
      },
    );
  }

  @override
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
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

        int remainingItems = documents.length - brandOffersListLength;
        int fetchCount = remainingItems >= 10 ? 10 : remainingItems;

        if (fetchCount == 0) {
          return OfferListAndLoadMoreEntity(
            offers: [],
            loadMoreButtonStatus: HideButton(),
          );
        }

        final int startValueIndex = brandOffersListLength;
        final int endValueIndex = startValueIndex + fetchCount;

        final List<OfferWithRealProductsValues?>
        hydratedOffers = await Future.wait(
          documents.sublist(startValueIndex, endValueIndex).map((doc) async {
            final Map<String, dynamic> docFields = doc['fields'];
            final Map<String, dynamic> normalMapValues = docFields.map(
              (String k, v) =>
                  MapEntry(k.toString(), dioHelper.fromFirestoreValue(v)),
            );
            final OfferModel offer = OfferModel.fromJson(normalMapValues);

            final List<OfferProductWithRealProductsValues?> realProducts =
                await Future.wait(
                  offer.offerProducts.map((op) async {
                    final ProductModel? product = await _fetchProduct(
                      partition:
                          op.productAddressHeadersEntity.productPartition,
                      brand: op.productAddressHeadersEntity.productBrand,
                      category: op.productAddressHeadersEntity.productCategory,
                      productId: op.productAddressHeadersEntity.productId,
                      cancelToken: cancelToken,
                    );

                    if (product == null) return null;

                    return OfferProductWithRealProductsValues(
                      offerProduct: product.copyWith(
                        productSpecifies: op.productSpecifies,
                        productAdditions: op.productAdditions,
                      ),
                      offerProductOfferPieces: op.offerProductOfferPieces,
                    );
                  }),
                );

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

        final finalOffers = hydratedOffers
            .whereType<OfferWithRealProductsValues>()
            .toList();

        final LoadMoreButtonStatus loadMoreButtonStatus =
            documents.length > (finalOffers.length + brandOffersListLength)
            ? ShowButton()
            : HideButton();

        return OfferListAndLoadMoreEntity(
          offers: finalOffers,
          loadMoreButtonStatus: loadMoreButtonStatus,
        );
      },
    );
  }

  @override
  Future<ProductListAndLoadMoreEntity> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}/$categoryId/${ServerEndPoints.productsCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) {
        List products = response.data["documents"] ?? [];
        int fetchCount = products.length >= 10 ? 10 : products.length;

        if (fetchCount == 0) {
          return ProductListAndLoadMoreEntity(
            products: [],
            loadMoreButtonStatus: HideButton(),
          );
        }

        List<ProductWithRealValues> finalProducts = [];
        for (int i = 0; i < fetchCount; i++) {
          final product = products[i];
          final Map<String, dynamic> docFields = product['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), dioHelper.fromFirestoreValue(v)),
          );
          finalProducts.add(
            ProductWithRealValues(
              productEntity: ProductModel.fromJson(normalMapValues),
            ),
          );
        }

        final LoadMoreButtonStatus loadMoreButtonStatus =
            products.length > finalProducts.length
            ? ShowButton()
            : HideButton();

        return ProductListAndLoadMoreEntity(
          products: finalProducts,
          loadMoreButtonStatus: loadMoreButtonStatus,
        );
      },
    );
  }

  @override
  Future<List<CategoryModel>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) {
        List categories = response.data["documents"] ?? [];
        List<CategoryModel> finalCategories = categories.map((category) {
          final Map<String, dynamic> docFields = category['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), dioHelper.fromFirestoreValue(v)),
          );
          return CategoryModel.fromJson(
            normalMapValues[ProductModel.productCategoryEndPoint],
          );
        }).toList();

        return finalCategories;
      },
    );
  }

  @override
  Future<OfferListAndLoadMoreEntity> getBrandOffers({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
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
          return OfferListAndLoadMoreEntity(
            offers: [],
            loadMoreButtonStatus: HideButton(),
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
                        final ProductModel? product = await _fetchProduct(
                          partition:
                              op.productAddressHeadersEntity.productPartition,
                          brand: op.productAddressHeadersEntity.productBrand,
                          category:
                              op.productAddressHeadersEntity.productCategory,
                          productId: op.productAddressHeadersEntity.productId,
                          cancelToken: cancelToken,
                        );

                        if (product == null) return null;

                        return OfferProductWithRealProductsValues(
                          offerProduct: product.copyWith(
                            productSpecifies: op.productSpecifies,
                            productAdditions: op.productAdditions,
                          ),
                          offerProductOfferPieces: op.offerProductOfferPieces,
                        );
                      }),
                    );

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

        final finalOffers = hydratedOffers
            .whereType<OfferWithRealProductsValues>()
            .toList();

        final LoadMoreButtonStatus loadMoreButtonStatus =
            documents.length > finalOffers.length ? ShowButton() : HideButton();

        return OfferListAndLoadMoreEntity(
          offers: finalOffers,
          loadMoreButtonStatus: loadMoreButtonStatus,
        );
      },
    );
  }
}
