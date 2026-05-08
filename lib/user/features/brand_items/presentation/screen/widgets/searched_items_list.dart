import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/offer_builder/offer_builder.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';

class SearchedItemsList extends StatelessWidget {
  const SearchedItemsList({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return AfterLoadingCustomWidget<BrandItemsCubit, BrandItemsStates>(
      selector: (BrandItemsStates state) => state.loadingSearchState,
      refreshFunction: () async {
        cubit.searchHandle(text: cubit.controller.text.trim());
      },
      builder: (_) =>
          BlocSelector<
            BrandItemsCubit,
            BrandItemsStates,
            (String? searchWord, List<RealValuesAbstractClass>?)
          >(
            selector: (BrandItemsStates state) =>
                (state.searchWord, state.searchedItems),
            builder:
                (
                  BuildContext searchContext,
                  (
                    String? searchWord,
                    List<RealValuesAbstractClass>? searchedItems,
                  )
                  searchData,
                ) {
                  final String? searchWord = searchData.$1;
                  final List<RealValuesAbstractClass>? searchedItems =
                      searchData.$2;
                  return ConditionalBuilder(
                    condition: searchedItems!.isEmpty,
                    builder: (_) => Padding(
                      padding: EdgeInsets.all(8.r),
                      child: SizedBox(
                        height: MediaQuery.sizeOf(searchContext).height - 250.h,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                    ),
                    fallback: (_) => Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: 11.w,
                        end: 11.w,
                      ),
                      child: MasonryGridView.count(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        crossAxisCount: 2,
                        mainAxisSpacing: 8.r,
                        crossAxisSpacing: 11.w,
                        itemBuilder:
                            (BuildContext productBuilderContext, int index) {
                              if (searchedItems[index]
                                  is ProductWithRealValues) {
                                final ProductWithRealValues product =
                                    searchedItems[index]
                                        as ProductWithRealValues;
                                return ProductBuilder(
                                  product: product,
                                  isUserScreen: true,
                                );
                              } else if (searchedItems[index]
                                  is OfferWithRealProductsValues) {
                                final OfferWithRealProductsValues offer =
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
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: searchedItems.length,
                      ),
                    ),
                  );
                },
          ),
    );
  }
}
