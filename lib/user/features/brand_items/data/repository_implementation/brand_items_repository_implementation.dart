import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';

import '../../domain/entities/offer_list_and_load_more_entity.dart';
import '../../domain/entities/product_list_and_load_more_entity.dart';
import '../data_source/brand_items_remote_data_source_abstraction.dart';

class BrandItemsRepositoryImplementation
    extends BrandItemsRepositoryAbstraction {
  final BrandItemsRemoteDataSourceAbstraction
  brandItemsRemoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  BrandItemsRepositoryImplementation({
    required this.brandItemsRemoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Map<String, Either<Failure, ProductListAndLoadMoreEntity>>>
  loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result =
        await brandItemsRemoteDataSourceAbstraction.getCategoryProducts(
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return {categoryId: Left(failure)};
    }

    final Response response = result.getOrElse(() => throw Exception());
    List products = response.data["documents"] ?? [];

    int remainingItems = products.length - categoryProductsListLength;
    int fetchCount = remainingItems >= 10 ? 10 : remainingItems;

    print("--------------------------------------------------");
    print("categoryProductsListLength: $categoryProductsListLength");
    print("products.length: ${products.length}");
    print("remainingItems: $remainingItems");
    print("fetchCount: $fetchCount");
    print("--------------------------------------------------");

    if (fetchCount == 0) {
      return {
        categoryId: Right(
          ProductListAndLoadMoreEntity(
            products: [],
            loadMoreButtonStatus: HideButton(),
          ),
        ),
      };
    }

    List<ProductWithRealValues> finalProducts = [];
    final int startValueIndex = categoryProductsListLength;
    final int endValueIndex = startValueIndex + fetchCount;
    for (int i = startValueIndex; i < endValueIndex; i++) {
      final product = products[i];
      final Map<String, dynamic> docFields = product['fields'];
      final Map<String, dynamic> normalMapValues = docFields.map(
        (String k, dynamic v) =>
            MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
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

    return {
      categoryId: Right(
        ProductListAndLoadMoreEntity(
          products: finalProducts,
          loadMoreButtonStatus: loadMoreButtonStatus,
        ),
      ),
    };
  }

  @override
  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result =
        await brandItemsRemoteDataSourceAbstraction.getBrandOffers(
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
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

    final List<Either<Failure, OfferWithRealProductsValues>> offersResult =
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

    final List<OfferWithRealProductsValues> offerItems = [];
    final List<FetchOfferFailure> offerFailures = [];

    for (final element in offersResult) {
      if (element.isRight()) {
        final OfferWithRealProductsValues offerItem = element.getOrElse(
          () => throw Exception(),
        );
        offerItems.add(offerItem);
      } else if (element.isLeft()) {
        final Failure failure = element.swap().getOrElse(
          () => throw Exception(),
        );
        if (failure is FetchOfferFailure) {
          offerFailures.add(failure);
        } else {
          return Left(failure);
        }
      }
    }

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
 
  Future<Map<String, Either<Failure, ProductListAndLoadMoreEntity>>>
  getCategoryProducts({
    required String partitionId,
    required String brandId,
    required List<String> categoriesIds,
    required CancelToken cancelToken,
  }) async {
    if (categoriesIds.isEmpty) {
      return Map<String, Either<Failure, ProductListAndLoadMoreEntity>>.from(
        {},
      );
    }

    final List<Map<String, Either<Failure, ProductListAndLoadMoreEntity>>>
    results = await Future.wait(
      categoriesIds.map((categoryId) async {
        final Either<Failure, Response> result =
            await brandItemsRemoteDataSourceAbstraction.getCategoryProducts(
              partitionId: partitionId,
              brandId: brandId,
              categoryId: categoryId,
              cancelToken: cancelToken,
            );

        if (result.isLeft()) {
          final Failure failure = result.swap().getOrElse(
            () => throw Exception(),
          );

          return {categoryId: Left(failure)};
        }

        final Response response = result.getOrElse(() => throw Exception());

        final List products = response.data["documents"] ?? [];

        final int fetchCount = products.length >= 10 ? 10 : products.length;

        if (fetchCount == 0) {
          return {
            categoryId: Right(
              ProductListAndLoadMoreEntity(
                products: [],
                loadMoreButtonStatus: HideButton(),
              ),
            ),
          };
        }

        final List<ProductWithRealValues> finalProducts = [];

        for (int i = 0; i < fetchCount; i++) {
          final product = products[i];

          final Map<String, dynamic> docFields = product['fields'];

          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, dynamic v) =>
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

        return {
          categoryId: Right(
            ProductListAndLoadMoreEntity(
              products: finalProducts,
              loadMoreButtonStatus: loadMoreButtonStatus,
            ),
          ),
        };
      }),
    );

    final Map<String, Either<Failure, ProductListAndLoadMoreEntity>> finalMap =
        {for (final map in results) ...map};

    return finalMap;
  }

  Future<Either<Failure, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result =
        await brandItemsRemoteDataSourceAbstraction.getBrandOffers(
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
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

    final List<Either<Failure, OfferWithRealProductsValues>> offersResult =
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

    final List<OfferWithRealProductsValues> offerItems = [];
    final List<FetchOfferFailure> offerFailures = [];

    for (final element in offersResult) {
      if (element.isRight()) {
        final OfferWithRealProductsValues offerItem = element.getOrElse(
          () => throw Exception(),
        );
        offerItems.add(offerItem);
      } else if (element.isLeft()) {
        final Failure failure = element.swap().getOrElse(
          () => throw Exception(),
        );
        if (failure is FetchOfferFailure) {
          offerFailures.add(failure);
        } else {
          return Left(failure);
        }
      }
    }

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

  Future<Either<Failure, List<CategoryEntity>>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result =
        await brandItemsRemoteDataSourceAbstraction.getCategories(
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    return result.fold((Failure failure) => Left(failure), (Response response) {
      List categories = response.data["documents"] ?? [];
      List<CategoryModel> finalCategories = categories.map((category) {
        final Map<String, dynamic> docFields = category['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        return CategoryModel.fromJson(normalMapValues);
      }).toList();

      return Right(finalCategories.map((model) => model.toEntity()).toList());
    });
  }

  @override
  Future<Either<Failure, BrandItemsData>> getBrandItemsData({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<CategoryEntity>> categoriesResult =
        await getCategories(
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    if (categoriesResult.isLeft()) {
      return Left(categoriesResult.swap().getOrElse(() => throw Exception()));
    }

    final List<CategoryEntity> categories = categoriesResult.getOrElse(
      () => throw Exception(),
    );

    final List<dynamic> results = await Future.wait([
      getCategoryProducts(
        partitionId: partitionId,
        brandId: brandId,
        categoriesIds: categories.map((c) => c.categoryId).toList(),
        cancelToken: cancelToken,
      ),
      getBrandOffers(
        partitionId: partitionId,
        brandId: brandId,
        cancelToken: cancelToken,
      ),
    ]);

    final Map<String, Either<Failure, ProductListAndLoadMoreEntity>>
    categoriesProductsResult = results[0];

    final Either<Failure, OfferListAndLoadMoreEntity> brandOffersResult =
        results[1];

    final BrandItemsData brandItemsData = BrandItemsData(
      categories: categories,
      categoriesProducts: categoriesProductsResult,
      brandOffers: brandOffersResult,
    );

    return Right(brandItemsData);
  }
}
