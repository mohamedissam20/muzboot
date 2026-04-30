import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brand_items/data/data_source/brand_items_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';

import '../../../../core/failures/failure_mapper.dart';
import '../../../../core/utils/app_constants.dart';
import '../../domain/entities/offer_list_and_load_more_entity.dart';
import '../../domain/entities/product_list_and_load_more_entity.dart';

class BrandItemsRemoteDataSourceImplementation
    extends BrandItemsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  BrandItemsRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<AppError, ProductListAndLoadMoreEntity>>
  loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}/$categoryId/${ServerEndPoints.productsCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        List products = response.data["documents"] ?? [];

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
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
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

        return Right(
          ProductListAndLoadMoreEntity(
            products: finalProducts,
            loadMoreButtonStatus: loadMoreButtonStatus,
          ),
        );
      },
    );
  }

  @override
  Future<Either<AppError, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.offersCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    if (result.isLeft()) {
      final AppError failure = result.swap().getOrElse(() => throw Exception());
      return Left(FailureMapper.fromObject(failure));
    }

    final Response response = result.getOrElse(() => throw Exception());
    List documents = response.data["documents"] ?? [];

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

    final int startValueIndex = brandOffersListLength;
    final int endValueIndex = startValueIndex + fetchCount;

    final List<OfferWithRealProductsValues?> hydratedOffers = await Future.wait(
      documents.sublist(startValueIndex, endValueIndex).map((doc) async {
        final Map<String, dynamic> docFields = doc['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        final OfferModel offer = OfferModel.fromJson(normalMapValues);

        final List<Either<AppError, OfferProductWithRealProductsValues>>
        realProducts = await Future.wait(
          offer.offerProducts.map((op) async {
            final productResult = await firebaseSharedService.fetchProduct(
              partition: op.productAddressHeadersEntity.productPartition,
              brand: op.productAddressHeadersEntity.productBrand,
              category: op.productAddressHeadersEntity.productCategory,
              productId: op.productAddressHeadersEntity.productId,
              cancelToken: cancelToken,
            );

            if (productResult.isLeft()) {
              final AppError failure = productResult.swap().getOrElse(
                () => throw Exception(),
              );
              return Left(failure);
            }

            final ProductModel product = productResult.getOrElse(
              () => throw Exception(),
            );

            return Right(
              OfferProductWithRealProductsValues(
                offerProduct: product.copyWith(
                  productSpecifies: op.productSpecifies,
                  productAdditions: op.productAdditions,
                ),
                offerProductOfferPieces: op.offerProductOfferPieces,
              ),
            );
          }),
        );

        final List<OfferProductWithRealProductsValues> cleanedProducts = [];

        for (final realProduct in realProducts) {
          if (realProduct.isLeft()) {
            return null;
          } else {
            cleanedProducts.add(realProduct.getOrElse(() => throw Exception()));
          }
        }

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

    return Right(
      OfferListAndLoadMoreEntity(
        offers: finalOffers,
        loadMoreButtonStatus: loadMoreButtonStatus,
      ),
    );
  }

  @override
  Future<Either<AppError, ProductListAndLoadMoreEntity>> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}/$categoryId/${ServerEndPoints.productsCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        List products = response.data["documents"] ?? [];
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
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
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

        return Right(
          ProductListAndLoadMoreEntity(
            products: finalProducts,
            loadMoreButtonStatus: loadMoreButtonStatus,
          ),
        );
      },
    );
  }

  @override
  Future<Either<AppError, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.offersCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    if (result.isLeft()) {
      final AppError failure = result.swap().getOrElse(() => throw Exception());
      return Left(FailureMapper.fromObject(failure));
    }

    final Response response = result.getOrElse(() => throw Exception());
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

    final List<OfferWithRealProductsValues?> hydratedOffers = await Future.wait(
      documents.take(fetchCount).map((doc) async {
        final Map<String, dynamic> docFields = doc['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        final OfferModel offer = OfferModel.fromJson(normalMapValues);

        final List<Either<AppError, OfferProductWithRealProductsValues>>
        realProducts = await Future.wait(
          offer.offerProducts.map((op) async {
            final productResult = await firebaseSharedService.fetchProduct(
              partition: op.productAddressHeadersEntity.productPartition,
              brand: op.productAddressHeadersEntity.productBrand,
              category: op.productAddressHeadersEntity.productCategory,
              productId: op.productAddressHeadersEntity.productId,
              cancelToken: cancelToken,
            );

            if (productResult.isLeft()) {
              final AppError failure = productResult.swap().getOrElse(
                () => throw Exception(),
              );
              return Left(failure);
            }

            final ProductModel product = productResult.getOrElse(
              () => throw Exception(),
            );

            return Right(
              OfferProductWithRealProductsValues(
                offerProduct: product.copyWith(
                  productSpecifies: op.productSpecifies,
                  productAdditions: op.productAdditions,
                ),
                offerProductOfferPieces: op.offerProductOfferPieces,
              ),
            );
          }),
        );

        final List<OfferProductWithRealProductsValues> cleanedProducts = [];

        for (final realProduct in realProducts) {
          if (realProduct.isLeft()) {
            return null;
          } else {
            cleanedProducts.add(realProduct.getOrElse(() => throw Exception()));
          }
        }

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

    return Right(
      OfferListAndLoadMoreEntity(
        offers: finalOffers,
        loadMoreButtonStatus: loadMoreButtonStatus,
      ),
    );
  }

  @override
  Future<Either<AppError, List<CategoryModel>>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.categoriesCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        List categories = response.data["documents"] ?? [];
        List<CategoryModel> finalCategories = categories.map((category) {
          final Map<String, dynamic> docFields = category['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
          );
          return CategoryModel.fromJson(
            normalMapValues[ProductModel.productCategoryEndPoint],
          );
        }).toList();

        return Right(finalCategories.map((model) => model.toEntity()).toList());
      },
    );
  }
}
