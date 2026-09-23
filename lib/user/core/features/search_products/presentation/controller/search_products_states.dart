import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

class SearchProductsStates extends Equatable {
  static const Object _unset = Object();

  final LoadingState loadingSearchState;
  final List<ProductEntity>? searchedItems;
  final String? searchWord;

  const SearchProductsStates({
    required this.loadingSearchState,
    required this.searchedItems,
    required this.searchWord,
  });

  factory SearchProductsStates.initial() =>
      SearchProductsStates(
        loadingSearchState: SuccessfulLoading(),
        searchedItems: List<ProductEntity>.of([]),
        searchWord: 'search by name',
      );

  SearchProductsStates copyWith({
    LoadingState? loadingSearchState,
    Object? searchedItems = _unset,
    Object? searchWord = _unset,
  }) {
    return SearchProductsStates(
      loadingSearchState: loadingSearchState ?? this.loadingSearchState,
      searchedItems: searchedItems == _unset
          ? this.searchedItems
          : searchedItems as List<ProductEntity>?,
      searchWord: searchWord == _unset
          ? this.searchWord
          : searchWord as String?,
    );
  }

  @override
  List<Object?> get props => [loadingSearchState, searchedItems, searchWord];
}
