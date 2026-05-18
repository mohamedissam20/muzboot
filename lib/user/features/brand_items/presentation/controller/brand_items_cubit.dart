import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/admin/injection_container.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_product_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/entities/offer_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_brand_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_brand_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/failures/failure.dart';

class BrandItemsData {
  final List<CategoryEntity> categories;
  final Map<String, Either<Failure, ProductListAndLoadMoreEntity>>
  categoriesProducts;
  final Either<Failure, OfferListAndLoadMoreEntity> brandOffers;

  BrandItemsData({
    required this.categories,
    required this.categoriesProducts,
    required this.brandOffers,
  });
}

class BrandItemsCubit extends Cubit<BrandItemsStates> {
  final GetCategoryUseCase getCategoryUseCase;
  final LoadMoreCategoryProductsUseCase loadMoreCategoryProductsUseCase;
  final LoadMoreBrandOffersUseCase loadMoreBrandOffersUseCase;
  final GetCategoryProductsUseCase getCategoryProductsUseCase;
  final GetBrandOffersUseCase getBrandOffersUseCase;

  BrandItemsCubit({
    required this.getCategoryUseCase,
    required this.loadMoreCategoryProductsUseCase,
    required this.loadMoreBrandOffersUseCase,
    required this.getCategoryProductsUseCase,
    required this.getBrandOffersUseCase,
  }) : super(BrandItemsStates.initial());

  CancelToken? getCategoryCancelToken;
  CancelToken? loadMoreBrandOffersCancelToken;
  Map<String, CancelToken?> loadMoreCategoryProductsCancelToken = {};
  Map<String, CancelToken?> getCategoriesProductsCancelTokens = {};
  CancelToken? getBrandOffersCancelToken;

  List<CategoryEntity> categories = [];
  Map<String, Either<Failure, ProductListAndLoadMoreEntity>>
  categoriesProducts = {};
  Map<String, ScrollController> categoryScrollControllers = {};
  Map<String, double> categoryScrollOffsets = {};
  Either<Failure, OfferListAndLoadMoreEntity>? brandOffers;

  double floatingHeaderHeight = 0.0; // Will be set dynamically

  final String offersString = "Offers123456484a8s864sc";

  @override
  void emit(BrandItemsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    getCategoryCancelToken?.cancel();
    loadMoreBrandOffersCancelToken?.cancel();
    loadMoreCategoryProductsCancelToken.forEach(
      (key, value) => value?.cancel(),
    );
    getCategoriesProductsCancelTokens.forEach((key, value) => value?.cancel());
    getBrandOffersCancelToken?.cancel();
    for (final controller in categoryScrollControllers.values) {
      controller.dispose();
    }
    return super.close();
  }

  Future<void> addOffer({required BrandEntity brandEntity}) async {
    final BrandModel brandModel = BrandModel.fromEntity(brandEntity);

    final PartitionModel partitionModel = PartitionModel.fromEntity(
      brandModel.brandPartition,
    );

    final CategoryModel categoryModel = CategoryModel.fromEntity(
      CategoryEntity(
        categoryId: "123456",
        categoryName: "messi",
        categoryImageURL:
            "https://lqvuynmnfdlmgieuzrls.supabase.co/storage/v1/object/public/furniture-1a005.appspot.com/partitions_images/123123/brands_images/ijOgnVDu2pRbURTHBvDak3UfUVs2/categories_images/05soccer-messi-mediumSquareAt3X.jpg",
        categoryPartition: partitionModel,
        categoryBrand: brandModel,
      ),
    );

    final String offerId = FirestoreMapper.firestoreAutoId();

    OfferProductModel getOfferProductModel(String offerProductId) {
      return OfferProductModel(
        productAddressHeadersEntity: ProductAddressHeadersEntity(
          productPartition: partitionModel.partitionId,
          productBrand: brandModel.brandId!,
          productCategory: categoryModel.categoryId,
          productId: offerProductId,
        ),
        offerProductOfferPieces: 2,
        productSpecifies: {
          'specify1': ["option1", "option2", "option3"],
          "specify2": ["option1", "option2", "option3"],
        },
        productAdditions: {'addition1': 50, 'addition2': 100, 'addition3': 150},
      );
    }

    final List<OfferProductModel> offerProducts = [
      getOfferProductModel("3h5sKoEmoSrVZYPTA4wu"),
      getOfferProductModel("5JBjWsqbJ7eUQbbHlCaR"),
      getOfferProductModel("6LwmRWGruOW80yj2vn2v"),
      getOfferProductModel("7Jn2hTdduGOytO1p9yDQ"),
    ];

    final List<Map<String, dynamic>> offerProductsFields = [];

    for (final offerProduct in offerProducts) {
      offerProductsFields.add({
        OfferProductModel.offerProductEndPoint: ProductAddressHeadersModel(
          productPartition:
              offerProduct.productAddressHeadersEntity.productPartition,
          productBrand: offerProduct.productAddressHeadersEntity.productBrand,
          productCategory:
              offerProduct.productAddressHeadersEntity.productCategory,
          productId: offerProduct.productAddressHeadersEntity.productId,
        ).toMap(),

        OfferProductModel.offerProductOfferPiecesEndPoint:
            offerProduct.offerProductOfferPieces,

        ProductModel.productSpecifiesEndPoint: offerProduct.productSpecifies,

        ProductModel.productAdditionsEndPoint: offerProduct.productAdditions,
      });
    }

    final Map<String, dynamic> baseFields = {
      OfferModel.offerIdEndPoint: FirestoreMapper.firestoreValue(offerId),
      OfferModel.offerProductsEndPoint: FirestoreMapper.firestoreValue(
        offerProductsFields,
      ),
      OfferModel.offerNameEndPoint: FirestoreMapper.firestoreValue('OFFER 1'),
      OfferModel.offerDescriptionEndPoint: FirestoreMapper.firestoreValue(
        'DESCRIPTION OF THE OFFER 1',
      ),
      OfferModel.offerNewPriceEndPoint: FirestoreMapper.firestoreValue(6),
      OfferModel.offerExpirationDateEndPoint: FirestoreMapper.firestoreValue(
        DateTime.now().add(const Duration(days: 4)),
      ),
      OfferModel.offerMaxPiecesEndPoint: FirestoreMapper.firestoreValue(10),
      OfferModel.offerPartitionEndPoint: FirestoreMapper.firestoreValue(
        partitionModel.toMap(),
      ),
      OfferModel.offerBrandEndPoint: FirestoreMapper.firestoreValue(
        brandModel.toMap(),
      ),
      OfferModel.offerFullStarsEndPoint: FirestoreMapper.firestoreValue(0),
      OfferModel.offerHalfStarsEndPoint: FirestoreMapper.firestoreValue(0),
      OfferModel.offerEmptyStarsEndPoint: FirestoreMapper.firestoreValue(5),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    await sl<DioHelper>().post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${partitionModel.partitionId}/${ServerEndPoints.brandsCollection}/${brandModel.brandId}/${ServerEndPoints.offersCollection}",
      queryParameters: {"documentId": offerId},
      data: data,
      cancelToken: CancelToken(),
      accessToken: UserAccessToken(),
    );
  }

  Future<void> addProduct({required BrandEntity brandEntity}) async {
    final BrandModel brandModel = BrandModel.fromEntity(brandEntity);

    final PartitionModel partitionModel = PartitionModel.fromEntity(
      brandModel.brandPartition,
    );

    final CategoryModel categoryModel = CategoryModel.fromEntity(
      CategoryEntity(
        categoryId: "123456",
        categoryName: "messi",
        categoryImageURL:
            "https://lqvuynmnfdlmgieuzrls.supabase.co/storage/v1/object/public/furniture-1a005.appspot.com/partitions_images/123123/brands_images/ijOgnVDu2pRbURTHBvDak3UfUVs2/categories_images/05soccer-messi-mediumSquareAt3X.jpg",
        categoryPartition: partitionModel,
        categoryBrand: brandModel,
      ),
    );

    final List<String> productImages = [
      "https://live.staticflickr.com/7354/10600521275_c1a8b57585_z.jpg",
      "https://public.bnbstatic.com/image-proxy/rs_lg_webp/static/content/square/images/4f14f172f6614c8a95fa33058ea6df20.jpg",
    ];

    final String productId = FirestoreMapper.firestoreAutoId();
    final Map<String, dynamic> baseFields = {
      ProductModel.productIdEndPoint: FirestoreMapper.firestoreValue(productId),
      ProductModel.productFullStarsEndPoint: FirestoreMapper.firestoreValue(0),
      ProductModel.productHalfStarsEndPoint: FirestoreMapper.firestoreValue(0),
      ProductModel.productEmptyStarsEndPoint: FirestoreMapper.firestoreValue(5),
      ProductModel.productDescriptionEndPoint: FirestoreMapper.firestoreValue(
        "PRODUCT10 DESCRIPTION",
      ),
      ProductModel.productNameEndPoint: FirestoreMapper.firestoreValue(
        "PRODUCT10 NAME",
      ),
      ProductModel.productPriceEndPoint: FirestoreMapper.firestoreValue(12),
      ProductModel.productSpecifiesEndPoint: FirestoreMapper.firestoreValue({
        'specify1': ["option1", "option2", "option3"],
        "specify2": ["option1", "option2", "option3"],
      }),
      ProductModel.productAdditionsEndPoint: FirestoreMapper.firestoreValue({
        'addition1': 50,
        'addition2': 100,
        'addition3': 150,
      }),
      ProductModel.productMaxPiecesEndPoint: FirestoreMapper.firestoreValue(10),
      ProductModel.productBrandEndPoint: FirestoreMapper.firestoreValue(
        brandModel.toMap(),
      ),
      ProductModel.productPartitionEndPoint: FirestoreMapper.firestoreValue(
        partitionModel.toMap(),
      ),
      ProductModel.productCategoryEndPoint: FirestoreMapper.firestoreValue(
        categoryModel.toMap(),
      ),
      ProductModel.productImagesEndPoint: FirestoreMapper.firestoreValue(
        productImages,
      ),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    await sl<DioHelper>().post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/123123/${ServerEndPoints.brandsCollection}/ijOgnVDu2pRbURTHBvDak3UfUVs2/${ServerEndPoints.categoriesCollection}/123456/${ServerEndPoints.productsCollection}",
      queryParameters: {"documentId": productId},
      data: data,
      cancelToken: CancelToken(),
      accessToken: UserAccessToken(),
    );
  }

  Future<void> getCategories({
    required String partitionId,
    required BrandEntity brandEntity,
  }) async {
    categories = [];

    emit(BrandItemsStates.initial());

    if (getCategoryCancelToken != null) {
      if (!getCategoryCancelToken!.isCancelled) {
        return;
      } else {
        getCategoryCancelToken = CancelToken();
      }
    } else {
      getCategoryCancelToken = CancelToken();
    }

    final Either<Failure, List<CategoryEntity>> categoriesResult =
        await getCategoryUseCase.call(
          partitionId: partitionId,
          brandId: brandEntity.brandId!,
          cancelToken: getCategoryCancelToken!,
        );

    getCategoryCancelToken?.cancel();

    if (categoriesResult.isLeft()) {
      final Failure failure = categoriesResult.swap().getOrElse(
        () => throw Exception(),
      );
      return emit(
        state.copyWith(loadingState: FailureLoading(failure.message)),
      );
    }

    categories = categoriesResult.getOrElse(() => throw Exception());

    emit(
      state.copyWith(
        loadingState: SuccessfulLoading(),
        selectedCategory: offersString,
      ),
    );

    getCategoryProductsOrBrandOffers(
      partitionId: partitionId,
      brandId: brandEntity.brandId!,
      categoryId: offersString,
    );
  }

  Future<void> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required String nextPageToken,
  }) async {
    if (loadMoreCategoryProductsCancelToken.containsKey(categoryId)) {
      if (!loadMoreCategoryProductsCancelToken[categoryId]!.isCancelled) {
        return;
      } else {
        loadMoreCategoryProductsCancelToken[categoryId] = CancelToken();
      }
    } else {
      loadMoreCategoryProductsCancelToken[categoryId] = CancelToken();
    }

    emit(
      state.copyWith(
        categoryLoadMoreButtonsStatus:
            Map<String, LoadMoreButtonStatus>.of(
              state.categoryLoadMoreButtonsStatus,
            )..update(
              categoryId,
              (LoadMoreButtonStatus oldValue) => LoadingButton(),
            ),
      ),
    );

    final loadMoreCategoryProductsResult = await loadMoreCategoryProductsUseCase
        .call(
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
          nextPageToken: nextPageToken,
          cancelToken: loadMoreCategoryProductsCancelToken[categoryId]!,
        );

    loadMoreCategoryProductsCancelToken[categoryId]?.cancel();

    if (loadMoreCategoryProductsResult.isLeft()) {
      final Failure failure = loadMoreCategoryProductsResult.swap().getOrElse(
        () => throw Exception(),
      );
      emit(
        state.copyWith(
          categoryLoadMoreButtonsStatus:
              Map<String, LoadMoreButtonStatus>.of(
                state.categoryLoadMoreButtonsStatus,
              )..update(
                categoryId,
                (LoadMoreButtonStatus oldValue) =>
                    ErrorButton(failure.message, nextPageToken),
              ),
        ),
      );
    } else {
      final ProductListAndLoadMoreEntity data = loadMoreCategoryProductsResult
          .getOrElse(() => throw Exception());
      categoriesProducts[categoryId]!
          .getOrElse(() => throw Exception())
          .products
          .addAll(data.products);

      emit(
        state.copyWith(
          categoryLoadMoreButtonsStatus:
              Map<String, LoadMoreButtonStatus>.of(
                state.categoryLoadMoreButtonsStatus,
              )..update(
                categoryId,
                (LoadMoreButtonStatus oldValue) => data.loadMoreButtonStatus,
              ),
        ),
      );
    }
  }

  Future<void> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required String nextPageToken,
  }) async {
    if (loadMoreBrandOffersCancelToken != null) {
      if (!loadMoreBrandOffersCancelToken!.isCancelled) {
        return;
      } else {
        loadMoreBrandOffersCancelToken = CancelToken();
      }
    } else {
      loadMoreBrandOffersCancelToken = CancelToken();
    }

    emit(state.copyWith(offersLoadMoreButtonStatus: LoadingButton()));

    final loadMoreBrandOffersResult = await loadMoreBrandOffersUseCase.call(
      partitionId: partitionId,
      brandId: brandId,
      nextPageToken: nextPageToken,
      cancelToken: loadMoreBrandOffersCancelToken!,
    );

    loadMoreBrandOffersCancelToken?.cancel();

    if (loadMoreBrandOffersResult.isLeft()) {
      final failure = loadMoreBrandOffersResult.swap().getOrElse(
        () => throw Exception(),
      );
      emit(
        state.copyWith(
          offersLoadMoreButtonStatus: ErrorButton(
            failure.message,
            nextPageToken,
          ),
        ),
      );
      return;
    }

    final offerListAndLoadMoreEntity = loadMoreBrandOffersResult.getOrElse(
      () => throw Exception(),
    );
    brandOffers!
        .getOrElse(() => throw Exception())
        .offers
        .addAll(offerListAndLoadMoreEntity.offers);

    emit(
      state.copyWith(
        offersLoadMoreButtonStatus:
            offerListAndLoadMoreEntity.loadMoreButtonStatus,
      ),
    );
    return;
  }

  Future<void> selectCategory({
    required String partitionId,
    required String brandId,
    required String categoryId,
  }) async {
    emit(state.copyWith(selectedCategory: categoryId));
    syncTopBarOffset(categoryId);
    
    if (categoryId == offersString) {
      if (brandOffers == null ||
          (brandOffers != null && brandOffers!.isLeft())) {
        await getCategoryProductsOrBrandOffers(
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
        );
      }
    } else {
      if (!categoriesProducts.containsKey(categoryId) ||
          (categoriesProducts.containsKey(categoryId) &&
              categoriesProducts[categoryId]!.isLeft())) {
        await getCategoryProductsOrBrandOffers(
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
        );
      }
    }
  }

  Future<void> getCategoryProductsOrBrandOffers({
    required String partitionId,
    required String brandId,
    required String categoryId,
  }) async {
    if (categoryId != offersString) {
      if (getCategoriesProductsCancelTokens.containsKey(categoryId)) {
        if (!getCategoriesProductsCancelTokens[categoryId]!.isCancelled) {
          return;
        } else {
          getCategoriesProductsCancelTokens[categoryId] = CancelToken();
        }
      } else {
        getCategoriesProductsCancelTokens[categoryId] = CancelToken();
      }

      categoriesProducts.remove(categoryId);
      categoryScrollControllers[categoryId]?.dispose();
      categoryScrollControllers.remove(categoryId);
      categoryScrollOffsets.remove(categoryId);
      emit(
        state.copyWith(
          categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
            state.categoryLoadMoreButtonsStatus,
          )..addAll({categoryId: LoadingButton()}),
        ),
      );

      final Either<Failure, ProductListAndLoadMoreEntity>
      getCategoryProductsResult = await getCategoryProductsUseCase.call(
        partitionId: partitionId,
        brandId: brandId,
        categoryId: categoryId,
        cancelToken: getCategoriesProductsCancelTokens[categoryId]!,
      );
      getCategoriesProductsCancelTokens[categoryId]!.cancel();

      if (getCategoryProductsResult.isLeft()) {
        final failure = getCategoryProductsResult.swap().getOrElse(
          () => throw Exception(),
        );
        categoriesProducts.addAll({categoryId: Left(failure)});
        emit(
          state.copyWith(
            categoryLoadMoreButtonsStatus:
                Map<String, LoadMoreButtonStatus>.of(
                  state.categoryLoadMoreButtonsStatus,
                )..update(
                  categoryId,
                  (LoadMoreButtonStatus oldValue) => HideButton(),
                ),
          ),
        );
      } else {
        final data = getCategoryProductsResult.getOrElse(
          () => throw Exception(),
        );
        categoriesProducts.addAll({categoryId: Right(data)});
        categoryScrollControllers[categoryId] = PersistingScrollController(
          categoryId: categoryId,
          cubit: this,
        );
        emit(
          state.copyWith(
            categoryLoadMoreButtonsStatus:
                Map<String, LoadMoreButtonStatus>.of(
                  state.categoryLoadMoreButtonsStatus,
                )..update(
                  categoryId,
                  (LoadMoreButtonStatus oldValue) => data.loadMoreButtonStatus,
                ),
          ),
        );
      }
    } else {
      if (getBrandOffersCancelToken != null) {
        if (!getBrandOffersCancelToken!.isCancelled) {
          return;
        } else {
          getBrandOffersCancelToken = CancelToken();
        }
      } else {
        getBrandOffersCancelToken = CancelToken();
      }

      brandOffers = null;
      categoryScrollControllers[offersString]?.dispose();
      categoryScrollControllers.remove(offersString);
      categoryScrollOffsets.remove(offersString);
      emit(state.copyWith(offersLoadMoreButtonStatus: LoadingButton()));

      final Either<Failure, OfferListAndLoadMoreEntity> getBrandOffersResult =
          await getBrandOffersUseCase.call(
            partitionId: partitionId,
            brandId: brandId,
            cancelToken: getBrandOffersCancelToken!,
          );
      getBrandOffersCancelToken?.cancel();

      if (getBrandOffersResult.isLeft()) {
        final failure = getBrandOffersResult.swap().getOrElse(
          () => throw Exception(),
        );
        brandOffers = Left(failure);
        emit(state.copyWith(offersLoadMoreButtonStatus: HideButton()));
      } else {
        final data = getBrandOffersResult.getOrElse(() => throw Exception());
        brandOffers = Right(data);
        categoryScrollControllers[offersString] = PersistingScrollController(
          categoryId: offersString,
          cubit: this,
        );
        emit(
          state.copyWith(offersLoadMoreButtonStatus: data.loadMoreButtonStatus),
        );
      }
    }
  }

  void searchState() {
    if (!state.isSearchState) {
      emit(state.copyWith(isSearchState: true));
    }
  }

  void cancelSearchState() {
    FocusManager.instance.primaryFocus!.unfocus();
    emit(state.copyWith(isSearchState: false));
  }

  void updateFloatingHeaderHeight(double height) {
    floatingHeaderHeight = height;
  }

  void updateTopBarOffset(double delta) {
    double newOffset = state.topBarOffset - delta;
    double max = floatingHeaderHeight;
    if (newOffset > 0.0) newOffset = 0.0;
    if (newOffset < -max) newOffset = -max;
    
    if (newOffset != state.topBarOffset) {
      emit(state.copyWith(topBarOffset: newOffset));
    }
  }

  void syncTopBarOffset(String categoryId) {
    double newTabOffset = categoryScrollOffsets[categoryId] ?? 0.0;
    double currentTopBar = state.topBarOffset;
    
    // The top bar must be at least at -newTabOffset so we don't see the dummy space.
    double minRequiredOffset = -newTabOffset;
    
    if (currentTopBar < minRequiredOffset) {
      // Top bar is too high up, bring it down just enough to cover the dummy space
      emit(state.copyWith(topBarOffset: minRequiredOffset > 0.0 ? 0.0 : minRequiredOffset));
    }
  }
}

class PersistingScrollController extends ScrollController {
  final String categoryId;
  final BrandItemsCubit cubit;
  double _lastOffset = 0.0;

  PersistingScrollController({
    required this.categoryId,
    required this.cubit,
  }) {
    _lastOffset = cubit.categoryScrollOffsets[categoryId] ?? 0.0;
    
    addListener(() {
      if (hasClients) {
        cubit.categoryScrollOffsets[categoryId] = offset;
        
        double delta = offset - _lastOffset;
        _lastOffset = offset;
        
        if (cubit.state.selectedCategory == categoryId) {
          cubit.updateTopBarOffset(delta);
        }
      }
    });
  }

  @override
  double get initialScrollOffset =>
      cubit.categoryScrollOffsets[categoryId] ?? 0.0;
}
