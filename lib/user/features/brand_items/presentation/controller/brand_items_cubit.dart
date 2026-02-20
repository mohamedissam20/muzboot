import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_brand_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_categories_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_searched_products_and_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_brand_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import '../../../../../shared/app_constants.dart';
import '../../../../../shared/failures/dio_failures.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/features/get_item/domain/use_cases/get_product_use_case.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import '../../../../../shared/shared_entities_and_models/item/real_values_abstract_class.dart';

class BrandItemsCubit extends Cubit<BrandItemsStates>{

  final GetCategoriesUseCase getCategoriesUseCase;
  final GetCategoryProductsUseCase getCategoryProductsUseCase;
  final LoadMoreCategoryProductsUseCase loadMoreCategoryProductsUseCase;
  final GetBrandOffersUseCase getBrandOffersUseCase;
  final LoadMoreBrandOffersUseCase loadMoreBrandOffersUseCase;
  final GetSearchedProductsAndOffersUseCase getSearchedProductsAndOffersUseCase;
  final GetProductUseCase getProductUseCase;

  BrandItemsCubit({
    required this.getCategoriesUseCase,
    required this.getCategoryProductsUseCase,
    required this.loadMoreCategoryProductsUseCase,
    required this.getBrandOffersUseCase,
    required this.loadMoreBrandOffersUseCase,
    required this.getSearchedProductsAndOffersUseCase,
    required this.getProductUseCase,
  }) : super(BrandItemsStates.initial());

  CancelToken? getCategoriesCancelToken;
  void cancelGetCategoriesToken()=> getCategoriesCancelToken?.cancel();

  List<CancelToken> getCategoriesProductsCancelToken = [];
  void cancelGetCategoriesProductsToken(){
    for(final CancelToken cancelToken in getCategoriesProductsCancelToken){
      cancelToken.cancel();
    }
  }

  CancelToken? getBrandOffersCancelToken;
  void cancelGetBrandOffersToken()=> getBrandOffersCancelToken?.cancel();

  Map<String,List<CancelToken>> getBrandOfferProductsCancelToken = {};
  void cancelGetBrandOfferProductsToken(){
    for (final MapEntry<String, List<CancelToken>> entry in getBrandOfferProductsCancelToken.entries) {
      for (final CancelToken cancelToken in entry.value) {
        cancelToken.cancel();
      }
    }
  }

  Map<String,List<CancelToken>> getSearchedOfferProductsCancelToken = {};
  void cancelGetSearchedOfferProductsToken(){
    for (final MapEntry<String, List<CancelToken>> entry in getSearchedOfferProductsCancelToken.entries) {
      for (final CancelToken cancelToken in entry.value) {
        cancelToken.cancel();
      }
    }
  }

  CancelToken? loadMoreBrandOffersCancelToken;
  CancelToken? loadMoreCategoryProductsCancelToken;
  CancelToken? getSearchedProductsAndOffersCancelToken;

  List<String> categories = [];
  Map<String,List<ProductWithRealValues>> categoriesProducts = {};
  List<OfferWithRealProductsValues> brandOffers = [];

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
    cancelGetBrandOfferProductsToken();
    cancelGetSearchedOfferProductsToken();
    loadMoreBrandOffersCancelToken?.cancel();
    getSearchedProductsAndOffersCancelToken?.cancel();
    loadMoreCategoryProductsCancelToken?.cancel();
    return super.close();
  }

  BrandItemsStates failState(Failure failure){
    return state.copyWith(loadingState: FailureLoading(failure.message));
  }

  Future<void> getCategories({
    required String partitionId,
    required BrandEntity brandEntity,
  })
  async {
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
      accessToken: AppConstants.accessToken,
      partitionId: partitionId,
      brandId: brandEntity.brandName,
      cancelToken: getCategoriesCancelToken!,
    );

    cancelGetCategoriesToken();

    if (gettingCategoriesResult.isLeft())
    {
      final failure = gettingCategoriesResult.swap().getOrElse(() => throw Exception());
      return emit(failState(failure));
    }
    else {
      final List<String> categoriesResult = gettingCategoriesResult.getOrElse(() => throw Exception());
      categories = categoriesResult;

      Failure? failure;

      final categoryButtons = <String, LoadMoreButtonStatus>{};
      LoadMoreButtonStatus? offersLoadMoreButtonStatus;
      await Future.wait([
        getCategoriesProducts(setFailure: (f) => failure ??=f,categoriesResult: categoriesResult, partitionId: partitionId, brandId: brandEntity.brandName,categoryButtons: categoryButtons),
        getBrandOffers(setFailure: (f) => failure ??=f,partitionId: partitionId, brandId: brandEntity.brandName,offersLoadMoreButtonStatus: offersLoadMoreButtonStatus),
      ]);

      if (failure != null) {
        return emit(failState(failure!));
      }

      emit(
        state.copyWith(
          loadingState: SuccessfulLoading(),
          selectedCategory: state.selectedCategory ?? (brandOffers.isEmpty ? categories.isNotEmpty ? categories.first : null : offersString),
          categoryLoadMoreButtonsStatus: categoryButtons,
          offersLoadMoreButtonStatus: offersLoadMoreButtonStatus,
        ),
      );
    }
  }

  Future<void> getCategoriesProducts({required void Function(Failure) setFailure,required List<String> categoriesResult,required String partitionId,required String brandId,required Map<String, LoadMoreButtonStatus> categoryButtons})
  async {

    bool isThereAnyError = false;

    await Future.wait(
      categoriesResult.map((category) async {

        if(isThereAnyError) return;

        final CancelToken ct = CancelToken();
        getCategoriesProductsCancelToken.add(ct);

        final res = await getCategoryProductsUseCase.call(
          accessToken: AppConstants.accessToken,
          partitionId: partitionId,
          brandId: brandId,
          categoryId: category,
          cancelToken: ct,
        );

        if (res.isLeft())
        {
          final failure = res.swap().getOrElse(() => throw Exception());
          isThereAnyError = true;
          setFailure(failure);
          return ;
        }
        else
        {
          final data = res.getOrElse(() => throw Exception());
          categoriesProducts[category] = data.products.map((product) => ProductWithRealValues(productEntity: product)).toList();
          categoryButtons[category] = data.loadMoreButtonStatus;
          return ;
        }
      }),
    );
  }

  Future<void> getBrandOffers({required void Function(Failure) setFailure,required String partitionId,required String brandId,required LoadMoreButtonStatus? offersLoadMoreButtonStatus})
  async {
    bool isThereAnyError = false;

    brandOffers = [];

    getBrandOffersCancelToken?.cancel();
    getBrandOffersCancelToken = CancelToken();

    final res = await getBrandOffersUseCase.call(
      accessToken: AppConstants.accessToken,
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: getBrandOffersCancelToken!,
    );

    cancelGetBrandOffersToken();

    if (res.isLeft()) {
      final failure = res.swap().getOrElse(() => throw Exception());
      setFailure(failure);
      return ;
    }

    final data = res.getOrElse(() => throw Exception());
    offersLoadMoreButtonStatus = data.loadMoreButtonStatus;
    for(final OfferModel offer in data.offers){
      List<CancelToken> temp = [];
      final List<OfferProductWithRealProductsValues?> realProducts = await Future.wait(
        offer.offerProducts.map((op) async {
          final ct = CancelToken();
          temp.add(ct);
          getBrandOfferProductsCancelToken.addAll({offer.offerId! : temp});

          if(isThereAnyError) return null;
          final productRes = await getProductUseCase.call(
            accessToken: AppConstants.accessToken,
            productAddressHeadersEntity: op.productAddressHeadersEntity,
            cancelToken: ct,
          );

          if (productRes.isLeft())
          {

            final failure = productRes.swap().getOrElse(() => throw Exception());
            if (failure is DocumentNotFoundFailure)
            {
              return null;
            }
            else
            {
              isThereAnyError = true;
              setFailure(failure);
              return null;
            }
          }
          else
          {
            final ProductEntity product = productRes.getOrElse(() => throw Exception());

            ProductEntity updatedProduct = product.copyWith(
              productSpecifies: op.productSpecifies,
              productAdditions: op.productAdditions,
            );

            return OfferProductWithRealProductsValues(
              offerProduct: updatedProduct,
              offerProductOfferPieces: op.offerProductOfferPieces,
            );
          }
        }),
      );
      cancelGetBrandOfferProductsToken();
      final cleanedProducts = realProducts.whereType<OfferProductWithRealProductsValues>().toList();
      final offerWithReal = OfferWithRealProductsValues(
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
      brandOffers.add(offerWithReal);
    }
  }

  Future<void> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
  })
  async{

    emit(
      state.copyWith(
        categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
          state.categoryLoadMoreButtonsStatus,
        )..update(
          categoryId,
              (LoadMoreButtonStatus oldValue) => LoadingButton(),
        ),
      ),
    );

    loadMoreCategoryProductsCancelToken?.cancel();
    loadMoreCategoryProductsCancelToken = CancelToken();

    final loadMoreCategoryProductsResult = await loadMoreCategoryProductsUseCase.call(
      accessToken: AppConstants.accessToken,
      partitionId: partitionId,
      brandId: brandId,
      categoryId: categoryId,
      categoryProductsListLength: categoriesProducts[categoryId]!.length,
      cancelToken: loadMoreCategoryProductsCancelToken!,
    );

    loadMoreCategoryProductsCancelToken?.cancel();

    if (loadMoreCategoryProductsResult.isLeft())
    {
      final failure = loadMoreCategoryProductsResult.swap().getOrElse(() => throw Exception());
      emit(
        state.copyWith(
          categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
            state.categoryLoadMoreButtonsStatus,
          )..update(
            categoryId,
                (LoadMoreButtonStatus oldValue) => ErrorButton(failure.message),
          ),
        ),
      );
      return ;
    }
    else
    {
      final data = loadMoreCategoryProductsResult.getOrElse(() => throw Exception());
      categoriesProducts[categoryId]!.addAll(
        data.products.map((product) => ProductWithRealValues(productEntity: product)).toList(),
      );
      emit(
        state.copyWith(
          categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
            state.categoryLoadMoreButtonsStatus,
          )..update(
            categoryId,
                (LoadMoreButtonStatus oldValue) => data.loadMoreButtonStatus,
          ),
        ),
      );
      return ;
    }
  }

  Future<void> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
  })
  async{
    emit(state.copyWith(offersLoadMoreButtonStatus: LoadingButton()));

    loadMoreBrandOffersCancelToken?.cancel();
    loadMoreBrandOffersCancelToken = CancelToken();

    final loadMoreBrandOffersResult = await loadMoreBrandOffersUseCase.call(
      accessToken: AppConstants.accessToken,
      partitionId: partitionId,
      brandId: brandId,
      brandOffersListLength: brandOffers.length,
      cancelToken: loadMoreBrandOffersCancelToken!,
    );

    loadMoreBrandOffersCancelToken?.cancel();

    if (loadMoreBrandOffersResult.isLeft())
    {
      final failure = loadMoreBrandOffersResult.swap().getOrElse(() => throw Exception());
      emit(
        state.copyWith(
          offersLoadMoreButtonStatus: ErrorButton(failure.message),
        ),
      );
      return ;
    }

    final offerListAndLoadMoreEntity = loadMoreBrandOffersResult.getOrElse(() => throw Exception());
    Failure? anyFailure;
    offerListAndLoadMoreEntity.offers.map((offer)async{
      List<CancelToken> temp = [];
      final List<OfferProductWithRealProductsValues?> realProducts = await Future.wait(
        offer.offerProducts.map((op) async {
          final ct = CancelToken();
          temp.add(ct);
          getBrandOfferProductsCancelToken.addAll({offer.offerId! : temp});

          if(anyFailure != null) return null;
          final productRes = await getProductUseCase.call(
            accessToken: AppConstants.accessToken,
            productAddressHeadersEntity: op.productAddressHeadersEntity,
            cancelToken: ct,
          );

          if (productRes.isLeft())
          {

            final failure = productRes.swap().getOrElse(() => throw Exception());
            if (failure is DocumentNotFoundFailure)
            {
              return null;
            }
            else
            {
              anyFailure = failure;
              return null;
            }
          }
          else
          {
            final ProductEntity product = productRes.getOrElse(() => throw Exception());

            ProductEntity updatedProduct = product.copyWith(
              productSpecifies: op.productSpecifies,
              productAdditions: op.productAdditions,
            );

            return OfferProductWithRealProductsValues(
              offerProduct: updatedProduct,
              offerProductOfferPieces: op.offerProductOfferPieces,
            );
          }
        }),
      );
      cancelGetBrandOfferProductsToken();
      final cleanedProducts = realProducts.whereType<OfferProductWithRealProductsValues>().toList();
      final offerWithReal = OfferWithRealProductsValues(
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
      brandOffers.add(offerWithReal);
    });
    emit(
      state.copyWith(
        offersLoadMoreButtonStatus: anyFailure != null ? ErrorButton(anyFailure!.message) : offerListAndLoadMoreEntity.loadMoreButtonStatus,
      ),
    );
    return ;
  }

  void selectCategory(String categoryName)
  {
    emit(
      state.copyWith(
        selectedCategory: categoryName,
      ),
    );
  }

  void searchState()
  {
    if(!state.isSearchState)
    {
      emit(
        state.copyWith(
          isSearchState: true,
          loadingSearchState:SuccessfulLoading(),
          searchWord: 'search by name',
          searchedItems: List<RealValuesAbstractClass>.of([]),
        ),
      );
    }
  }

  void cancelSearchState()
  {
    FocusManager.instance.primaryFocus!.unfocus();
    controller.clear();
    emit(
      state.copyWith(
        isSearchState: false,
        loadingSearchState:SuccessfulLoading(),
        searchWord: null,
        searchedItems: null,
      ),
    );
  }

  Future<void> searchHandle({
    required String text,
  })
  async {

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
      accessToken: AppConstants.accessToken,
      searchText: text,
      cancelToken: getSearchedProductsAndOffersCancelToken!,
    );

    getSearchedProductsAndOffersCancelToken?.cancel();

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      if (failure is! CancelTokenFailure) {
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
    List<CancelToken> temp = [];
    Failure? anyFailure;
    final List<RealValuesAbstractClass?> searchedItems = await Future.wait(
      productsAndOffers.map((element) async {
        if(anyFailure != null) return null;

        if (element is ProductEntity) {
          return ProductWithRealValues(productEntity: element);
        }

        if (element is OfferEntity) {
          final realOfferProducts = <OfferProductWithRealProductsValues>[];

          for (final op in element.offerProducts) {
            final ct = CancelToken();
            temp.add(ct);
            getSearchedOfferProductsCancelToken.addAll({element.offerId! : temp});

            final productRes = await getProductUseCase.call(
              accessToken: AppConstants.accessToken,
              productAddressHeadersEntity: op.productAddressHeadersEntity,
              cancelToken: ct,
            );

            if (productRes.isLeft()) {
              final failure = productRes.swap().getOrElse(() => throw Exception());

              if (failure is DocumentNotFoundFailure)
              {
                return null;
              }
              else
              {
                if (failure is! CancelTokenFailure) {
                  anyFailure = failure;
                  emit(
                    state.copyWith(
                      loadingSearchState: FailureLoading(failure.message),
                      searchedItems: null,
                      searchWord: null,
                    ),
                  );
                }
                return null;
              }
            }

            final product = productRes.getOrElse(() => throw Exception());
            final updatedProduct = product.copyWith(
              productSpecifies: op.productSpecifies,
              productAdditions: op.productAdditions,
            );

            realOfferProducts.add(
              OfferProductWithRealProductsValues(
                offerProduct: updatedProduct,
                offerProductOfferPieces: op.offerProductOfferPieces,
              ),
            );
          }

          return OfferWithRealProductsValues(
            offerId: element.offerId!,
            offerProducts: realOfferProducts,
            offerName: element.offerName,
            offerDescription: element.offerDescription,
            offerNewPrice: element.offerNewPrice,
            offerExpirationDate: element.offerExpirationDate,
            offerMaxPieces: element.offerMaxPieces,
            offerPartition: element.offerPartition,
            offerBrand: element.offerBrand,
            offerFullStars: element.offerFullStars,
            offerHalfStars: element.offerHalfStars,
            offerEmptyStars: element.offerEmptyStars,
          );
        }

        throw Exception();
      }),
    );
    cancelGetSearchedOfferProductsToken();
    if(anyFailure != null){
      emit(
        state.copyWith(
          loadingSearchState: FailureLoading(anyFailure!.message),
          searchedItems: null,
          searchWord: null,
        ),
      );
    }
    else{
      emit(
        state.copyWith(
          loadingSearchState: SuccessfulLoading(),
          searchWord: "No results found",
          searchedItems: searchedItems.whereType<RealValuesAbstractClass>().toList(),
        ),
      );
    }
  }
}
