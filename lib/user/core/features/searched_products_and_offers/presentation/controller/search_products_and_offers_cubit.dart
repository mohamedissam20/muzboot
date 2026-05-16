import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/domain/use_cases/get_searched_products_and_offers_use_case.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/controller/search_products_and_offers_states.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

class SearchProductsAndOffersCubit
    extends Cubit<SearchProductsAndOffersStates> {
  final GetSearchedProductsAndOffersUseCase getSearchedProductsAndOffersUseCase;
  SearchProductsAndOffersCubit({
    required this.getSearchedProductsAndOffersUseCase,
  }) : super(SearchProductsAndOffersStates.initial());

  @override
  void emit(SearchProductsAndOffersStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  TextEditingController controller = TextEditingController();

  CancelToken? getSearchedProductsAndOffersCancelToken;

  @override
  Future<void> close() {
    getSearchedProductsAndOffersCancelToken?.cancel();
    return super.close();
  }

  void cleanData() {
    getSearchedProductsAndOffersCancelToken?.cancel();
    controller.clear();
    emit(SearchProductsAndOffersStates.initial());
  }

  Future<void> searchHandle({required String text}) async {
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
      searchText: text,
      cancelToken: getSearchedProductsAndOffersCancelToken!,
    );

    getSearchedProductsAndOffersCancelToken?.cancel();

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

    final productsAndOffers = result.getOrElse(() => throw Exception());

    emit(
      state.copyWith(
        loadingSearchState: SuccessfulLoading(),
        searchWord: "No results found",
        searchedItems: productsAndOffers,
      ),
    );
  }
}
