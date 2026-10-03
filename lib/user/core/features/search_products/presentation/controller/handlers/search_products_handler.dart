import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/search_products/domain/use_case/get_searched_products_use_case.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../search_products_cubit.dart';

class SearchProductsHandler {
  final SearchProductsCubit _cubit;
  final GetSearchedProductsUseCase getSearchedProductsUseCase;

  SearchProductsHandler(
    this._cubit, {
    required this.getSearchedProductsUseCase,
  });

  CancelToken? getSearchedProductsCancelToken;

  Future<void> searchHandle({required String text}) async {
    if (_cubit.isClosed) return;

    getSearchedProductsCancelToken?.cancel();
    getSearchedProductsCancelToken = CancelToken();
    _cubit.getSearchedProductsCancelToken = getSearchedProductsCancelToken;

    if (text.trim().isEmpty) {
      if (getSearchedProductsCancelToken!.isCancelled) return;
      _cubit.emit(
        _cubit.state.copyWith(
          loadingSearchState: SuccessfulLoading(),
          searchWord: 'search by name',
          searchedItems: List<ProductEntity>.of([]),
        ),
      );
      return;
    }

    _cubit.emit(
      _cubit.state.copyWith(
        loadingSearchState: Loading(),
        searchWord: null,
        searchedItems: null,
      ),
    );

    final result = await getSearchedProductsUseCase.call(
      searchText: text,
      cancelToken: getSearchedProductsCancelToken!,
    );

    if (_cubit.isClosed) return;

    getSearchedProductsCancelToken?.cancel();

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      if (failure is! CancelledRequestFailure) {
        _cubit.emit(
          _cubit.state.copyWith(
            loadingSearchState: FailureLoading(failure.message),
            searchedItems: null,
            searchWord: null,
          ),
        );
      }
      return;
    }

    final products = result.getOrElse(() => throw Exception());

    _cubit.emit(
      _cubit.state.copyWith(
        loadingSearchState: SuccessfulLoading(),
        searchWord: 'No results found',
        searchedItems: products,
      ),
    );
  }

  void dispose() {
    getSearchedProductsCancelToken?.cancel();
  }
}
