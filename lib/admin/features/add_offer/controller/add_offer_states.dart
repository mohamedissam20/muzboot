import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

import '../../../../user/core/utils/app_constants.dart';
import '../../../../user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';

class AddOfferStates extends Equatable {
  static const _unset = Object();

  final Map<String, LoadMoreButtonStatus> categoryLoadMoreButtonsStatus;
  final bool isSearchState;
  final LoadingState loadingState;
  final LoadingState loadingSearchState;
  final String? selectedCategory;
  final List<ProductWithRealValues>? searchedItems;
  final String? searchWord;
  final List<OfferProductWithRealProductsValues> selectedProducts;

  const AddOfferStates({
    required this.categoryLoadMoreButtonsStatus,
    required this.isSearchState,
    required this.loadingState,
    required this.loadingSearchState,
    required this.selectedCategory,
    required this.searchedItems,
    required this.searchWord,
    required this.selectedProducts,
  });

  factory AddOfferStates.initial() {
    return AddOfferStates(
      categoryLoadMoreButtonsStatus: {},
      isSearchState: false,
      loadingState: Loading(),
      loadingSearchState: SuccessfulLoading(),
      selectedCategory: null,
      searchedItems: null,
      searchWord: null,
      selectedProducts: [],
    );
  }

  AddOfferStates copyWith({
    Map<String, LoadMoreButtonStatus>? categoryLoadMoreButtonsStatus,
    bool? isSearchState,
    LoadingState? loadingState,
    LoadingState? loadingSearchState,
    String? selectedCategory,
    Object? searchedItems = _unset,
    Object? searchWord = _unset,
    List<OfferProductWithRealProductsValues>? selectedProducts,
  }) {
    return AddOfferStates(
      categoryLoadMoreButtonsStatus:
          categoryLoadMoreButtonsStatus ?? this.categoryLoadMoreButtonsStatus,
      isSearchState: isSearchState ?? this.isSearchState,
      loadingState: loadingState ?? this.loadingState,
      loadingSearchState: loadingSearchState ?? this.loadingSearchState,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchedItems: searchedItems == _unset
          ? this.searchedItems
          : searchedItems as List<ProductWithRealValues>?,
      searchWord: searchWord == _unset
          ? this.searchWord
          : searchWord as String?,
      selectedProducts: selectedProducts ?? this.selectedProducts,
    );
  }

  @override
  List<Object?> get props => [
    categoryLoadMoreButtonsStatus,
    isSearchState,
    loadingState,
    loadingSearchState,
    selectedCategory,
    searchedItems,
    searchWord,
    selectedProducts,
  ];
}
