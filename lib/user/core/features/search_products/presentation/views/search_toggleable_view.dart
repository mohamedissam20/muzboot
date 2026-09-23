import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/injection_container.dart' as di;
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:shopping/user/core/features/search_products/presentation/controller/search_products_cubit.dart';
import 'package:shopping/user/core/features/search_products/presentation/controller/search_products_states.dart';
import 'package:shopping/user/core/features/search_products/presentation/views/widgets/cancel_button.dart';
import 'package:shopping/user/core/features/search_products/presentation/views/widgets/search_bar_text_form_field.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class SearchProductBuilder extends StatelessWidget {
  final VoidCallback onCancelPressed;
  final bool isSearchState;
  final Widget child;

  const SearchProductBuilder({super.key, required this.onCancelPressed, required this.isSearchState, required this.child});

  Widget Function(Widget, Animation<double>) customBuilder() => (Widget child, Animation<double> animation) {
    final isSearch = child.key == const ValueKey('search');
    final slideAnimation = Tween<Offset>(begin: Offset(0, isSearch ? 0.1 : -0.1), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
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
          ? BlocProvider(
              key: const ValueKey('search'),
              create: (context) => di.sl<SearchProductsCubit>(),
              child: Padding(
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
                      child: AfterLoadingCustomWidget<SearchProductsCubit, SearchProductsStates>(
                        selector: (SearchProductsStates state) => state.loadingSearchState,
                        refreshFunction: () async {
                          final SearchProductsCubit cubit = context.read<SearchProductsCubit>();
                          cubit.searchHandle(text: cubit.controller.text.trim());
                        },
                        builder: (_) => BlocSelector<SearchProductsCubit, SearchProductsStates, (String? searchWord, List<ProductEntity>?)>(
                          selector: (SearchProductsStates state) => (state.searchWord, state.searchedItems),
                          builder: (BuildContext searchContext, (String? searchWord, List<ProductEntity>? searchedItems) searchData) {
                            final String? searchWord = searchData.$1;
                            final List<ProductEntity>? searchedItems = searchData.$2;

                            return ConditionalBuilder(
                              condition: searchedItems!.isEmpty,
                              builder: (_) => SizedBox(
                                height: MediaQuery.sizeOf(searchContext).height - 250.h,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      searchWord!,
                                      style: TextStyles.font24Regular(context: searchContext).copyWith(color: ColorManager.grey(context: searchContext)),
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
                                      itemBuilder: (BuildContext productBuilderContext, int index) {
                                        final ProductEntity product = searchedItems[index];
                                        return ProductBuilder(product: product, isUserScreen: true);
                                      },
                                      physics: NeverScrollableScrollPhysics(),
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
              ),
            )
          : child,
    );
  }
}
