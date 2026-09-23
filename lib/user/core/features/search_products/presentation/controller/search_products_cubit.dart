import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/search_products/domain/use_case/get_searched_products_use_case.dart';
import 'package:shopping/user/core/features/search_products/presentation/controller/search_products_states.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../item/domain/entities/product_entities/product_entity.dart';

class SearchProductsCubit
    extends Cubit<SearchProductsStates> {
  final GetSearchedProductsUseCase getSearchedProductsUseCase;
  SearchProductsCubit({
    required this.getSearchedProductsUseCase,
  }) : super(SearchProductsStates.initial());

  @override
  void emit(SearchProductsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  TextEditingController controller = TextEditingController();

  CancelToken? getSearchedProductsCancelToken;

  @override
  Future<void> close() {
    getSearchedProductsCancelToken?.cancel();
    return super.close();
  }

  Future<void> searchHandle({required String text}) async {
    getSearchedProductsCancelToken?.cancel();
    getSearchedProductsCancelToken = CancelToken();

    if (text.trim().isEmpty) {
      if (getSearchedProductsCancelToken!.isCancelled) return;
      emit(
        state.copyWith(
          loadingSearchState: SuccessfulLoading(),
          searchWord: 'search by name',
          searchedItems: List<ProductEntity>.of([]),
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

    final result = await getSearchedProductsUseCase.call(
      searchText: text,
      cancelToken: getSearchedProductsCancelToken!,
    );

    getSearchedProductsCancelToken?.cancel();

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

    final products = result.getOrElse(() => throw Exception());

    emit(
      state.copyWith(
        loadingSearchState: SuccessfulLoading(),
        searchWord: "No results found",
        searchedItems: products,
      ),
    );
  }
}
