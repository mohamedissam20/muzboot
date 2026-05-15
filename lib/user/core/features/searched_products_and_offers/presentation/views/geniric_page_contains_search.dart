import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/injection_container.dart' as di;
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/offer_builder/offer_builder.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/controller/search_products_and_offers_cubit.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/controller/search_products_and_offers_states.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/views/widgets/cancel_button.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/views/widgets/search_bar_text_form_field.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class GeniricPageContainsSearch<C extends StateStreamable<S>, S>
    extends StatelessWidget {
  final bool Function(S state) selector;
  final VoidCallback onCancelPressed;
  final Widget child;
  const GeniricPageContainsSearch({
    super.key,
    required this.selector,
    required this.onCancelPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext navigationContext) {
    return BlocSelector<C, S, bool>(
      selector: selector,
      builder: (BuildContext context, bool isSearchState) {
        return SizedBox.expand(
          child: SearchToggableView(
            onCancelPressed: onCancelPressed,
            isSearchState: isSearchState,
            child: child,
          ),
        );
      },
    );
  }
}

class SearchToggableView extends StatelessWidget {
  final VoidCallback onCancelPressed;
  final bool isSearchState;
  final Widget child;
  const SearchToggableView({
    super.key,
    required this.onCancelPressed,
    required this.isSearchState,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => di.sl<SearchProductsAndOffersCubit>(),
    child: SearchProductAndOffersBuilder(
      onCancelPressed: onCancelPressed,
      isSearchState: isSearchState,
      child: child,
    ),
  );
}

class SearchProductAndOffersBuilder extends StatelessWidget {
  final VoidCallback onCancelPressed;
  final bool isSearchState;
  final Widget child;
  const SearchProductAndOffersBuilder({
    super.key,
    required this.onCancelPressed,
    required this.isSearchState,
    required this.child,
  });

  Widget Function(Widget, Animation<double>) customBuilder() =>
      (Widget child, Animation<double> animation) {
        final isSearch = child.key == const ValueKey('search');
        final slideAnimation = Tween<Offset>(
          begin: Offset(0, isSearch ? 0.1 : -0.1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slideAnimation, child: child),
        );
      };

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: customBuilder(),
      child: isSearchState
          ? Padding(
              key: const ValueKey('search'),
              padding: EdgeInsets.all(8.r),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: const SearchBarTextFormField()),
                      CancelButton(onCancelPressed: onCancelPressed),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Expanded(
                    child:
                        AfterLoadingCustomWidget<
                          SearchProductsAndOffersCubit,
                          SearchProductsAndOffersStates
                        >(
                          selector: (SearchProductsAndOffersStates state) =>
                              state.loadingSearchState,
                          refreshFunction: () async {
                            final SearchProductsAndOffersCubit cubit = context
                                .read<SearchProductsAndOffersCubit>();
                            cubit.searchHandle(
                              text: cubit.controller.text.trim(),
                            );
                          },
                          builder: (_) =>
                              BlocSelector<
                                SearchProductsAndOffersCubit,
                                SearchProductsAndOffersStates,
                                (String? searchWord, List<dynamic>?)
                              >(
                                selector:
                                    (SearchProductsAndOffersStates state) =>
                                        (state.searchWord, state.searchedItems),
                                builder:
                                    (
                                      BuildContext searchContext,
                                      (
                                        String? searchWord,
                                        List<dynamic>? searchedItems,
                                      )
                                      searchData,
                                    ) {
                                      final String? searchWord = searchData.$1;
                                      final List<dynamic>? searchedItems =
                                          searchData.$2;

                                      return ConditionalBuilder(
                                        condition: searchedItems!.isEmpty,
                                        builder: (_) => SizedBox(
                                          height:
                                              MediaQuery.sizeOf(
                                                searchContext,
                                              ).height -
                                              250.h,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                searchWord!,
                                                style:
                                                    TextStyles.font24Regular(
                                                      context: searchContext,
                                                    ).copyWith(
                                                      color: ColorManager.grey(
                                                        context: searchContext,
                                                      ),
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        fallback: (_) => SingleChildScrollView(
                                          child: Column(
                                            children: [
                                              MasonryGridView.count(
                                                padding: EdgeInsets.zero,
                                                shrinkWrap: true,
                                                crossAxisCount: 2,
                                                mainAxisSpacing: 8.r,
                                                crossAxisSpacing: 11.w,
                                                itemBuilder:
                                                    (
                                                      BuildContext
                                                      productBuilderContext,
                                                      int index,
                                                    ) {
                                                      if (searchedItems[index]
                                                          is ProductWithRealValues) {
                                                        final ProductWithRealValues
                                                        product =
                                                            searchedItems[index]
                                                                as ProductWithRealValues;
                                                        return ProductBuilder(
                                                          product: product,
                                                          isUserScreen: true,
                                                        );
                                                      } else if (searchedItems[index]
                                                          is OfferWithRealProductsValues) {
                                                        final OfferWithRealProductsValues
                                                        offer =
                                                            searchedItems[index]
                                                                as OfferWithRealProductsValues;
                                                        return OfferBuilder(
                                                          offer: offer,
                                                          isUserScreen: true,
                                                        );
                                                      } else {
                                                        return SizedBox.shrink();
                                                      }
                                                    },
                                                physics:
                                                    NeverScrollableScrollPhysics(),
                                                itemCount: searchedItems.length,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                              ),
                        ),
                  ),
                ],
              ),
            )
          : child,
    );
  }
}
