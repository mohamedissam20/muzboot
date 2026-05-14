import 'package:equatable/equatable.dart';

import '../../../../core/utils/app_constants.dart';

class BrandItemsStates extends Equatable {
  static const _unset = Object();

  final Map<String, LoadMoreButtonStatus> categoryLoadMoreButtonsStatus;
  final bool isSearchState;
  final LoadingState loadingState;
  final String? selectedCategory;
  final LoadMoreButtonStatus offersLoadMoreButtonStatus;

  const BrandItemsStates({
    required this.categoryLoadMoreButtonsStatus,
    required this.isSearchState,
    required this.loadingState,
    required this.selectedCategory,
    required this.offersLoadMoreButtonStatus,
  });

  factory BrandItemsStates.initial() {
    return BrandItemsStates(
      categoryLoadMoreButtonsStatus: {},
      isSearchState: false,
      loadingState: Loading(),
      selectedCategory: null,
      offersLoadMoreButtonStatus: HideButton(),
    );
  }

  BrandItemsStates copyWith({
    Map<String, LoadMoreButtonStatus>? categoryLoadMoreButtonsStatus,
    bool? isSearchState,
    LoadingState? loadingState,
    Object? selectedCategory = _unset,
    LoadMoreButtonStatus? offersLoadMoreButtonStatus,
  }) {
    return BrandItemsStates(
      categoryLoadMoreButtonsStatus:
          categoryLoadMoreButtonsStatus ?? this.categoryLoadMoreButtonsStatus,
      isSearchState: isSearchState ?? this.isSearchState,
      loadingState: loadingState ?? this.loadingState,
      selectedCategory: selectedCategory == _unset
          ? this.selectedCategory
          : selectedCategory as String?,
      offersLoadMoreButtonStatus:
          offersLoadMoreButtonStatus ?? this.offersLoadMoreButtonStatus,
    );
  }

  @override
  List<Object?> get props => [
    categoryLoadMoreButtonsStatus,
    isSearchState,
    loadingState,
    selectedCategory,
    offersLoadMoreButtonStatus,
  ];
}
