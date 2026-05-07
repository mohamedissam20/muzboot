import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/admin/injection_container.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_brand_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_categories_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_brand_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/domain/use_cases/get_searched_products_and_offers_use_case.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class BrandItemsCubit extends Cubit<BrandItemsStates> {
  final GetCategoriesUseCase getCategoriesUseCase;
  final GetCategoryProductsUseCase getCategoryProductsUseCase;
  final LoadMoreCategoryProductsUseCase loadMoreCategoryProductsUseCase;
  final GetBrandOffersUseCase getBrandOffersUseCase;
  final LoadMoreBrandOffersUseCase loadMoreBrandOffersUseCase;
  final GetSearchedProductsAndOffersUseCase getSearchedProductsAndOffersUseCase;

  BrandItemsCubit({
    required this.getCategoriesUseCase,
    required this.getCategoryProductsUseCase,
    required this.loadMoreCategoryProductsUseCase,
    required this.getBrandOffersUseCase,
    required this.loadMoreBrandOffersUseCase,
    required this.getSearchedProductsAndOffersUseCase,
  }) : super(BrandItemsStates.initial());

  CancelToken? getCategoriesCancelToken;
  void cancelGetCategoriesToken() => getCategoriesCancelToken?.cancel();

  CancelToken? getCategoriesProductsCancelToken;
  void cancelGetCategoriesProductsToken() => getCategoriesProductsCancelToken?.cancel();

  CancelToken? getBrandOffersCancelToken;
  void cancelGetBrandOffersToken() => getBrandOffersCancelToken?.cancel();

  CancelToken? loadMoreBrandOffersCancelToken;
  CancelToken? loadMoreCategoryProductsCancelToken;
  CancelToken? getSearchedProductsAndOffersCancelToken;

  List<CategoryEntity> categories = [];
  Map<String, List<ProductWithRealValues>> categoriesProducts = {};
  List brandOffers = [];

  final String offersString = "Offers123456484a8s864sc";

  TextEditingController controller = TextEditingController();

  @override
  void emit(BrandItemsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelGetCategoriesToken();
    cancelGetCategoriesProductsToken();
    cancelGetBrandOffersToken();
    loadMoreBrandOffersCancelToken?.cancel();
    getSearchedProductsAndOffersCancelToken?.cancel();
    loadMoreCategoryProductsCancelToken?.cancel();
    return super.close();
  }

  BrandItemsStates failState(Failure failure) {
    return state.copyWith(loadingState: FailureLoading(failure.message));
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
        "PRODUCT1 DESCRIPTION",
      ),
      ProductModel.productNameEndPoint: FirestoreMapper.firestoreValue(
        "PRODUCT1 NAME",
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
    categoriesProducts = {};
    brandOffers = [];

    emit(
      state.copyWith(
        searchedItems: null,
        searchWord: null,
        loadingState: Loading(),
        categoryLoadMoreButtonsStatus: {},
        isSearchState: false,
        offersLoadMoreButtonStatus: HideButton(),
      ),
    );

    getCategoriesCancelToken?.cancel();
    getCategoriesCancelToken = CancelToken();

    final gettingCategoriesResult = await getCategoriesUseCase.call(
      partitionId: partitionId,
      brandId: brandEntity.brandId!,
      cancelToken: getCategoriesCancelToken!,
    );

    cancelGetCategoriesToken();

    if (gettingCategoriesResult.isLeft()) {
      final failure = gettingCategoriesResult.swap().getOrElse(
        () => throw Exception(),
      );
      return emit(failState(failure));
    } else {
      final List<CategoryEntity> categoriesResult = gettingCategoriesResult
          .getOrElse(() => throw Exception());
      categories = categoriesResult;

      final categoryButtons = <String, LoadMoreButtonStatus>{};
      LoadMoreButtonStatus? offersLoadMoreButton;

      getCategoriesProductsCancelToken?.cancel();
      getCategoriesProductsCancelToken = CancelToken();

      List<Either<Failure, Map<String,ProductListAndLoadMoreEntity>>> list = await getCategoryProductsUseCase.call(
          partitionId: partitionId,
          brandId: brandEntity.brandId!,
          categoriesIds: categoriesResult.map((category) => category.categoryId).toList(),
          cancelToken: getCategoriesProductsCancelToken!,
        );

      for(var data in list){
        if(data.isLeft()){
          final failure = data.swap().getOrElse(() => throw Exception());
          return emit(failState(failure));
        }else{
          final Map<String,ProductListAndLoadMoreEntity> map = data.getOrElse(() => throw Exception());
          map.forEach((key, value) {
            categoriesProducts[key] = value.products;
            categoryButtons[key] = value.loadMoreButtonStatus;
          });
        }
      }

      // await Future.wait([
      //   getCategoriesProducts(
      //     setFailure: (f) => failure ??= f,
      //     categoriesResult: categoriesResult,
      //     partitionId: partitionId,
      //     brandId: brandEntity.brandId!,
      //     categoryButtons: categoryButtons,
      //   ),
      //   // getBrandOffers(
      //   //   setFailure: (f) => failure ??= f,
      //   //   partitionId: partitionId,
      //   //   brandId: brandEntity.brandId!,
      //   // ).then((status) => offersLoadMoreButton = status),
      // ]);

      emit(
        state.copyWith(
          loadingState: SuccessfulLoading(),
          selectedCategory:
              state.selectedCategory ??
              (brandOffers.isEmpty
                  ? categories.isNotEmpty
                        ? categories.first.categoryId
                        : null
                  : offersString),
          categoryLoadMoreButtonsStatus: categoryButtons,
          offersLoadMoreButtonStatus: offersLoadMoreButton,
        ),
      );
    }
  }

  // Future<void> getCategoriesProducts({
  //   required void Function(Failure) setFailure,
  //   required List<CategoryEntity> categoriesResult,
  //   required String partitionId,
  //   required String brandId,
  //   required Map<String, LoadMoreButtonStatus> categoryButtons,
  // }) async {
  //   bool isThereAnyError = false;

  //   await Future.wait(
  //     categoriesResult.map((category) async {
  //       if (isThereAnyError) return;

  //       final CancelToken ct = CancelToken();
  //       getCategoriesProductsCancelToken.add(ct);

  //       final res = await getCategoryProductsUseCase.call(
  //         partitionId: partitionId,
  //         brandId: brandId,
  //         categoryId: category.categoryId,
  //         cancelToken: ct,
  //       );

  //       if (res.isLeft()) {
  //         final failure = res.swap().getOrElse(() => throw Exception());
  //         isThereAnyError = true;
  //         setFailure(failure);
  //         return;
  //       } else {
  //         final data = res.getOrElse(() => throw Exception());
  //         for(var product in data.products){
  //           print("************************");
  //           print(product.productEntity);
  //           print("************************");
  //         }
  //         categoriesProducts[category.categoryId] = data.products;
  //         categoryButtons[category.categoryId] = data.loadMoreButtonStatus;
  //         return;
  //       }
  //     }),
  //   );
  // }

  Future<LoadMoreButtonStatus?> getBrandOffers({
    required void Function(Failure) setFailure,
    required String partitionId,
    required String brandId,
  }) async {
    brandOffers = [];

    getBrandOffersCancelToken?.cancel();
    getBrandOffersCancelToken = CancelToken();

    final res = await getBrandOffersUseCase.call(
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: getBrandOffersCancelToken!,
    );

    cancelGetBrandOffersToken();

    if (res.isLeft()) {
      final failure = res.swap().getOrElse(() => throw Exception());
      setFailure(failure);
      return null;
    }

    final data = res.getOrElse(() => throw Exception());
    brandOffers = data.offers;
    return data.loadMoreButtonStatus;
  }

  Future<void> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
  }) async {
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

    loadMoreCategoryProductsCancelToken?.cancel();
    loadMoreCategoryProductsCancelToken = CancelToken();

    final loadMoreCategoryProductsResult = await loadMoreCategoryProductsUseCase
        .call(
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
          categoryProductsListLength: categoriesProducts[categoryId]!.length,
          cancelToken: loadMoreCategoryProductsCancelToken!,
        );

    loadMoreCategoryProductsCancelToken?.cancel();

    if (loadMoreCategoryProductsResult.isLeft()) {
      final failure = loadMoreCategoryProductsResult.swap().getOrElse(
        () => throw Exception(),
      );
      emit(
        state.copyWith(
          categoryLoadMoreButtonsStatus:
              Map<String, LoadMoreButtonStatus>.of(
                state.categoryLoadMoreButtonsStatus,
              )..update(
                categoryId,
                (LoadMoreButtonStatus oldValue) => ErrorButton(failure.message),
              ),
        ),
      );
      return;
    } else {
      final data = loadMoreCategoryProductsResult.getOrElse(
        () => throw Exception(),
      );
      categoriesProducts[categoryId]!.addAll(data.products);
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
      return;
    }
  }

  Future<void> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
  }) async {
    emit(state.copyWith(offersLoadMoreButtonStatus: LoadingButton()));

    loadMoreBrandOffersCancelToken?.cancel();
    loadMoreBrandOffersCancelToken = CancelToken();

    final loadMoreBrandOffersResult = await loadMoreBrandOffersUseCase.call(
      partitionId: partitionId,
      brandId: brandId,
      brandOffersListLength: brandOffers.length,
      cancelToken: loadMoreBrandOffersCancelToken!,
    );

    loadMoreBrandOffersCancelToken?.cancel();

    if (loadMoreBrandOffersResult.isLeft()) {
      final failure = loadMoreBrandOffersResult.swap().getOrElse(
        () => throw Exception(),
      );
      emit(
        state.copyWith(
          offersLoadMoreButtonStatus: ErrorButton(failure.message),
        ),
      );
      return;
    }

    final offerListAndLoadMoreEntity = loadMoreBrandOffersResult.getOrElse(
      () => throw Exception(),
    );
    brandOffers.addAll(offerListAndLoadMoreEntity.offers);

    emit(
      state.copyWith(
        offersLoadMoreButtonStatus:
            offerListAndLoadMoreEntity.loadMoreButtonStatus,
      ),
    );
    return;
  }

  void selectCategory(String categoryId) {
    emit(state.copyWith(selectedCategory: categoryId));
  }

  void searchState() {
    if (!state.isSearchState) {
      emit(
        state.copyWith(
          isSearchState: true,
          loadingSearchState: SuccessfulLoading(),
          searchWord: 'search by name',
          searchedItems: List<RealValuesAbstractClass>.of([]),
        ),
      );
    }
  }

  void cancelSearchState() {
    FocusManager.instance.primaryFocus!.unfocus();
    controller.clear();
    emit(
      state.copyWith(
        isSearchState: false,
        loadingSearchState: SuccessfulLoading(),
        searchWord: null,
        searchedItems: null,
      ),
    );
  }

  Future<void> searchHandle({required String text}) async {
    getSearchedProductsAndOffersCancelToken?.cancel();
    getSearchedProductsAndOffersCancelToken = CancelToken();

    if (text.trim().isEmpty) {
      if (getSearchedProductsAndOffersCancelToken!.isCancelled) return;
      emit(
        state.copyWith(
          loadingSearchState: SuccessfulLoading(),
          searchWord: 'search by name',
          searchedItems: List<RealValuesAbstractClass>.of([]),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        loadingSearchState: Loading(),
        searchWord: null,
        searchedItems: null,
      ),
    );

    final result = await getSearchedProductsAndOffersUseCase.call(
      searchText: text,
      cancelToken: getSearchedProductsAndOffersCancelToken!,
    );

    getSearchedProductsAndOffersCancelToken?.cancel();

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      if (failure is! CancelledRequestFailure) {
        emit(
          state.copyWith(
            loadingSearchState: FailureLoading(failure.message),
            searchedItems: null,
            searchWord: null,
          ),
        );
      }
      return;
    }

    final productsAndOffers = result.getOrElse(() => throw Exception());

    emit(
      state.copyWith(
        loadingSearchState: SuccessfulLoading(),
        searchWord: "No results found",
        searchedItems: productsAndOffers,
      ),
    );
  }
}
