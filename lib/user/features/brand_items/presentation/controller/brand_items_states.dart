import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../../../core/utils/app_constants.dart';

class BrandItemsStates extends Equatable {
  static const _unset = Object();

  final Map<String, LoadMoreButtonStatus> categoryLoadMoreButtonsStatus;
  final bool isSearchState;
  final LoadingState loadingState;
  final LoadingState loadingSearchState;
  final String? selectedCategory;
  final LoadMoreButtonStatus offersLoadMoreButtonStatus;
  final List<RealValuesAbstractClass>? searchedItems;
  final String? searchWord;

  const BrandItemsStates({
    required this.categoryLoadMoreButtonsStatus,
    required this.isSearchState,
    required this.loadingState,
    required this.loadingSearchState,
    required this.selectedCategory,
    required this.offersLoadMoreButtonStatus,
    required this.searchedItems,
    required this.searchWord,
  });

  factory BrandItemsStates.initial() {
    return BrandItemsStates(
      categoryLoadMoreButtonsStatus: {},
      isSearchState: false,
      loadingState: Loading(),
      loadingSearchState: SuccessfulLoading(),
      selectedCategory: null,
      offersLoadMoreButtonStatus: HideButton(),
      searchedItems: null,
      searchWord: null,
    );
  }

  BrandItemsStates copyWith({
    Map<String, LoadMoreButtonStatus>? categoryLoadMoreButtonsStatus,
    bool? isSearchState,
    LoadingState? loadingState,
    LoadingState? loadingSearchState,
    Object? selectedCategory = _unset,
    LoadMoreButtonStatus? offersLoadMoreButtonStatus,
    Object? searchedItems = _unset,
    Object? searchWord = _unset,
  }) {
    return BrandItemsStates(
      categoryLoadMoreButtonsStatus:
          categoryLoadMoreButtonsStatus ?? this.categoryLoadMoreButtonsStatus,
      isSearchState: isSearchState ?? this.isSearchState,
      loadingState: loadingState ?? this.loadingState,
      loadingSearchState: loadingSearchState ?? this.loadingSearchState,
      selectedCategory: selectedCategory == _unset
          ? this.selectedCategory
          : selectedCategory as String?,
      offersLoadMoreButtonStatus:
          offersLoadMoreButtonStatus ?? this.offersLoadMoreButtonStatus,
      searchedItems: searchedItems == _unset
          ? this.searchedItems
          : searchedItems as List<RealValuesAbstractClass>?,
      searchWord: searchWord == _unset
          ? this.searchWord
          : searchWord as String?,
    );
  }

  @override
  List<Object?> get props => [
    categoryLoadMoreButtonsStatus,
    isSearchState,
    loadingState,
    loadingSearchState,
    selectedCategory,
    offersLoadMoreButtonStatus,
    searchedItems,
    searchWord,
  ];
}
