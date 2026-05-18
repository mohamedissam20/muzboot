import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';

import '../brand_items_screen.dart';

class Categories extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const Categories({super.key, required this.itemsScreenParametersEntity});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return SizedBox(
      height: 66.h,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SizedBox(width: 8.r),
                  GestureDetector(
                    onTap: () {
                      cubit.selectCategory(
                        partitionId: itemsScreenParametersEntity.partitionId,
                        brandId: itemsScreenParametersEntity.brandEntity.brandId!,
                        categoryId: cubit.offersString,
                      );
                    },
                    child: BlocSelector<BrandItemsCubit, BrandItemsStates, bool>(
                      selector: (BrandItemsStates state) =>
                          state.selectedCategory == cubit.offersString,
                      builder:
                          (
                            BuildContext offerCategoryContext,
                            bool isOfferCategorySelected,
                          ) {
                            return AnimatedContainer(
                              duration: Duration(milliseconds: 300),
                              height: 50.r,
                              decoration: BoxDecoration(
                                color: isOfferCategorySelected
                                    ? ColorManager.appMainColor(
                                        context: offerCategoryContext,
                                      )
                                    : ColorManager.appMainColorReverse(
                                        context: offerCategoryContext,
                                      ),
                                borderRadius: BorderRadius.circular(25.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 6.r,
                                    offset: Offset(0, 3.r),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              padding: EdgeInsets.all(8.0.r),
                              child: Center(
                                child: Text(
                                  "Offers",
                                  style:
                                      TextStyles.font20Regular(
                                        context: offerCategoryContext,
                                      ).copyWith(
                                        color: isOfferCategorySelected
                                            ? ColorManager.themeSameColor(
                                                context: offerCategoryContext,
                                              )
                                            : ColorManager.themeReverseColor(
                                                context: offerCategoryContext,
                                              ),
                                        fontWeight: isOfferCategorySelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                ),
                              ),
                            );
                          },
                    ),
                  ),
                  SizedBox(width: 8.r),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (_, index) =>
                        BlocSelector<
                          BrandItemsCubit,
                          BrandItemsStates,
                          String?
                        >(
                          selector: (BrandItemsStates state) =>
                              state.selectedCategory,
                          builder:
                              (
                                BuildContext categoriesContext,
                                String? selectedCategory,
                              ) {
                                return GestureDetector(
                                  onTap: () {
                                    cubit.selectCategory(
                                      partitionId: itemsScreenParametersEntity.partitionId,
                                      brandId: itemsScreenParametersEntity.brandEntity.brandId!,
                                      categoryId: cubit.categories[index].categoryId,
                                    );
                                  },
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration: Duration(milliseconds: 300),
                                      decoration: BoxDecoration(
                                        color:
                                            selectedCategory ==
                                                cubit
                                                    .categories[index]
                                                    .categoryId
                                            ? ColorManager.appMainColor(
                                                context: categoriesContext,
                                              )
                                            : ColorManager.appMainColorReverse(
                                                context: categoriesContext,
                                              ),
                                        borderRadius: BorderRadius.circular(
                                          25.r,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.05,
                                            ),
                                            blurRadius: 6.r,
                                            offset: Offset(0, 3.r),
                                          ),
                                        ],
                                      ),
                                      height: 50.r,
                                      clipBehavior: Clip.antiAliasWithSaveLayer,
                                      padding: EdgeInsets.all(8.0.r),
                                      child: Center(
                                        child: Text(
                                          cubit.categories[index].categoryName,
                                          style:
                                              TextStyles.font20Regular(
                                                context: categoriesContext,
                                              ).copyWith(
                                                color:
                                                    selectedCategory ==
                                                        cubit
                                                            .categories[index]
                                                            .categoryId
                                                    ? ColorManager.themeSameColor(
                                                        context:
                                                            categoriesContext,
                                                      )
                                                    : ColorManager.themeReverseColor(
                                                        context:
                                                            categoriesContext,
                                                      ),
                                                fontWeight:
                                                    selectedCategory ==
                                                        cubit
                                                            .categories[index]
                                                            .categoryId
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                        ),
                    separatorBuilder: (_, __) => SizedBox(width: 8.r),
                    itemCount: cubit.categories.length,
                  ),
                  SizedBox(width: 8.r),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
