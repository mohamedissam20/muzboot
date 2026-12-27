import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/presentation/product_card/product_builder.dart';
import 'package:shopping/user/core/features/search_products/presentation/controller/search_products_cubit.dart';
import 'package:shopping/user/core/features/search_products/presentation/controller/search_products_states.dart';
import 'package:shopping/user/core/features/search_products/presentation/views/search_toggleable_view.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/dependency_injection/injection_container.dart' as di;

class SearchProductsBuilder extends StatelessWidget {
  final VoidCallback onCancelPressed;
  final bool isSearchState;
  final Widget child;
  final String hintText;
  final String emptyHintText;
  final String notFoundHintText;

  const SearchProductsBuilder({
    super.key,
    required this.onCancelPressed,
    required this.isSearchState,
    required this.child,
    this.hintText = 'Search products...',
    this.emptyHintText = 'Search by name',
    this.notFoundHintText = 'No results found',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<SearchProductsCubit>(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<SearchProductsCubit>();
          return BlocSelector<
            SearchProductsCubit,
            SearchProductsStates,
            ({
              bool isLoading,
              String? failureMessage,
              List<ProductEntity>? results,
            })
          >(
            selector: (state) => (
              isLoading: state.loadingSearchState is Loading,
              failureMessage: state.loadingSearchState is FailureLoading
                  ? (state.loadingSearchState as FailureLoading).message
                  : null,
              results: state.searchedItems,
            ),
            builder: (context, searchData) {
              return SearchProductBuilder<ProductEntity>(
                onCancelPressed: onCancelPressed,
                isSearchState: isSearchState,
                controller: cubit.controller,
                query: cubit.controller.text,
                hintText: hintText,
                emptyHintText: emptyHintText,
                notFoundHintText: notFoundHintText,
                onQueryChanged: (query) =>
                    cubit.searchHandle(text: query.trim()),
                results: searchData.results ?? const <ProductEntity>[],
                resultsLayout: SearchResultsLayout.masonryGrid,
                isLoading: searchData.isLoading,
                failureMessage: searchData.failureMessage,
                onRetry: () =>
                    cubit.searchHandle(text: cubit.controller.text.trim()),
                itemBuilder: (context, product) =>
                    ProductBuilder(product: product, isUserScreen: true),
                child: child,
              );
            },
          );
        },
      ),
    );
  }
}
