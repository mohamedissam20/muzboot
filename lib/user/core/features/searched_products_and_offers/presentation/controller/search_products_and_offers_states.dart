import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

class SearchProductsAndOffersStates extends Equatable {
  static const Object _unset = Object();

  final LoadingState loadingSearchState;
  final List<dynamic>? searchedItems;
  final String? searchWord;

  const SearchProductsAndOffersStates({
    required this.loadingSearchState,
    required this.searchedItems,
    required this.searchWord,
  });

  factory SearchProductsAndOffersStates.initial() =>
      SearchProductsAndOffersStates(
        loadingSearchState: SuccessfulLoading(),
        searchedItems: List<RealValuesAbstractClass>.of([]),
        searchWord: 'search by name',
      );

  SearchProductsAndOffersStates copyWith({
    LoadingState? loadingSearchState,
    Object? searchedItems = _unset,
    Object? searchWord = _unset,
  }) {
    return SearchProductsAndOffersStates(
      loadingSearchState: loadingSearchState ?? this.loadingSearchState,
      searchedItems: searchedItems == _unset
          ? this.searchedItems
          : searchedItems as List<dynamic>?,
      searchWord: searchWord == _unset
          ? this.searchWord
          : searchWord as String?,
    );
  }

  @override
  List<Object?> get props => [loadingSearchState, searchedItems, searchWord];
}
