import 'package:equatable/equatable.dart';

import '../../../../core/utils/app_constants.dart';

class BrandItemsStates extends Equatable {
  static const _unset = Object();

  final Map<String, LoadMoreButtonStatus> categoryLoadMoreButtonsStatus;
  final bool isSearchState;
  final LoadingState loadingState;
  final String? selectedCategory;
  final LoadMoreButtonStatus offersLoadMoreButtonStatus;
  final double topBarOffset;

  const BrandItemsStates({
    required this.categoryLoadMoreButtonsStatus,
    required this.isSearchState,
    required this.loadingState,
    required this.selectedCategory,
    required this.offersLoadMoreButtonStatus,
    required this.topBarOffset,
  });

  factory BrandItemsStates.initial() {
    return BrandItemsStates(
      categoryLoadMoreButtonsStatus: {},
      isSearchState: false,
      loadingState: Loading(),
      selectedCategory: null,
      offersLoadMoreButtonStatus: HideButton(),
      topBarOffset: 0.0,
    );
  }

  BrandItemsStates copyWith({
    Map<String, LoadMoreButtonStatus>? categoryLoadMoreButtonsStatus,
    bool? isSearchState,
    LoadingState? loadingState,
    Object? selectedCategory = _unset,
    LoadMoreButtonStatus? offersLoadMoreButtonStatus,
    double? topBarOffset,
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
      topBarOffset: topBarOffset ?? this.topBarOffset,
    );
  }

  @override
  List<Object?> get props => [
    categoryLoadMoreButtonsStatus,
    isSearchState,
    loadingState,
    selectedCategory,
    offersLoadMoreButtonStatus,
    topBarOffset,
  ];
}
