import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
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

    final List<Either<AppError, OfferWithRealProductsValues>> offersResult =
        await Future.wait(
          documents.sublist(startValueIndex, endValueIndex).map((doc) async {
            final Map<String, dynamic> docFields = doc['fields'];
            final Map<String, dynamic> normalMapValues = docFields.map(
              (String k, v) =>
                  MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
            );
            final offer = OfferModel.fromJson(normalMapValues);

            return await sharedRepositoryImplementationMethods.fetchOffer(
              partition: offer.offerPartition,
              brand: offer.offerBrand,
              offerId: offer.offerId!,
              cancelToken: cancelToken,
            );
          }).toList(),
        );

    final List<OfferWithRealProductsValues> offerItems = offersResult
        .where((element) => element.isRight())
        .map((element) => element.getOrElse(() => throw Exception()))
        .toList();

    final List<AppError> offerFailures = offersResult
        .where((element) => element.isLeft())
        .map((element) => element.swap().getOrElse(() => throw Exception()))
        .toList();

    final List all = [...offerItems, ...offerFailures];

    final LoadMoreButtonStatus loadMoreButtonStatus =
        documents.length > (all.length + brandOffersListLength)
        ? ShowButton()
        : HideButton();

    return Right(
      OfferListAndLoadMoreEntity(
        offers: all,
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

    final int startValueIndex = 0;
    final int endValueIndex = fetchCount;

    final List<Either<AppError, OfferWithRealProductsValues>> offersResult =
        await Future.wait(
          documents.sublist(startValueIndex, endValueIndex).map((doc) async {
            final Map<String, dynamic> docFields = doc['fields'];
            final Map<String, dynamic> normalMapValues = docFields.map(
              (String k, v) =>
                  MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
            );
            final offer = OfferModel.fromJson(normalMapValues);

            return await sharedRepositoryImplementationMethods.fetchOffer(
              partition: offer.offerPartition,
              brand: offer.offerBrand,
              offerId: offer.offerId!,
              cancelToken: cancelToken,
            );
          }).toList(),
        );

    final List<OfferWithRealProductsValues> offerItems = offersResult
        .where((element) => element.isRight())
        .map((element) => element.getOrElse(() => throw Exception()))
        .toList();

    final List<AppError> offerFailures = offersResult
        .where((element) => element.isLeft())
        .map((element) => element.swap().getOrElse(() => throw Exception()))
        .toList();

    final List all = [...offerItems, ...offerFailures];

    final LoadMoreButtonStatus loadMoreButtonStatus =
        documents.length > all.length ? ShowButton() : HideButton();

    return Right(
      OfferListAndLoadMoreEntity(
        offers: all,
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
