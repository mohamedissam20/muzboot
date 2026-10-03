import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/search_products/domain/use_case/get_searched_products_use_case.dart';
import 'package:shopping/user/core/features/search_products/presentation/controller/search_products_states.dart';

import 'handlers/search_products_handler.dart';

class SearchProductsCubit extends Cubit<SearchProductsStates> {
  final GetSearchedProductsUseCase getSearchedProductsUseCase;

  late final SearchProductsHandler searchProductsHandler;

  SearchProductsCubit({
    required this.getSearchedProductsUseCase,
  }) : super(SearchProductsStates.initial()) {
    searchProductsHandler = SearchProductsHandler(
      this,
      getSearchedProductsUseCase: getSearchedProductsUseCase,
    );
  }

  @override
  void emit(SearchProductsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  TextEditingController controller = TextEditingController();

  CancelToken? getSearchedProductsCancelToken;

  @override
  Future<void> close() async {
    searchProductsHandler.dispose();
    controller.dispose();
    await super.close();
  }

  Future<void> searchHandle({required String text}) =>
      searchProductsHandler.searchHandle(text: text);
}
