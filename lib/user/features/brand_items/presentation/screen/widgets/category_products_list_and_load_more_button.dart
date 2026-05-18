import 'dart:io';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/initializing_list_failure.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/refresh_indicator.dart';

import '../brand_items_screen.dart';

class CategoryProductsListAndLoadMoreButton extends StatelessWidget {
  final String categoryId;
  final ItemsScreenParametersEntity itemsScreenParametersEntity;

  const CategoryProductsListAndLoadMoreButton({
    super.key,
    required this.categoryId,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return BlocSelector<
      BrandItemsCubit,
      BrandItemsStates,
      LoadMoreButtonStatus?
    >(
      selector: (BrandItemsStates state) =>
          state.categoryLoadMoreButtonsStatus[categoryId],
      builder:
          (
            BuildContext categoryLoadMoreContext,
            LoadMoreButtonStatus? loadMoreButtonStatus,
          ) {
            return ConditionalBuilder(
              condition: cubit.categoriesProducts.containsKey(categoryId),
              builder: (_) {
                final Either<Failure, ProductListAndLoadMoreEntity>
                categoryItemsListAndButtonStatusEither =
                    cubit.categoriesProducts[categoryId]!;
                return ConditionalBuilder(
                  condition: categoryItemsListAndButtonStatusEither.isLeft(),
                  builder: (_) => SizedBox.expand(
                    child: InitializingListFailure(
                      failure: categoryItemsListAndButtonStatusEither
                          .swap()
                          .getOrElse(() => throw Exception()),
                      categoryId: categoryId,
                      itemsScreenParametersEntity: itemsScreenParametersEntity,
                    ),
                  ),
                  fallback: (_) {
                    final ProductListAndLoadMoreEntity
                    productListAndLoadMoreEntity =
                        categoryItemsListAndButtonStatusEither.getOrElse(
                          () => throw Exception(),
                        );
                    return CustomMaterialIndicator(
                      elevation: 0,
                      displacement: 0,
                      backgroundColor: Colors.transparent,
                      edgeOffset: cubit.floatingHeaderHeight,
                      indicatorBuilder: refreshIndicatorBuilder(),
                      onRefresh: ()async{
                        cubit.getCategoryProductsOrBrandOffers(
                          partitionId: itemsScreenParametersEntity.partitionId,
                          brandId: itemsScreenParametersEntity.brandEntity.brandId!,
                          categoryId: categoryId,
                        );
                      },
                      child: ConditionalBuilder(
                        condition: productListAndLoadMoreEntity.products.isNotEmpty,
                        builder: (_) => SingleChildScrollView(
                          controller: cubit.categoryScrollControllers[categoryId],
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              SizedBox(height: cubit.floatingHeaderHeight),
                              MasonryGridView.count(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                crossAxisCount: 2,
                                mainAxisSpacing: 8.r,
                                crossAxisSpacing: 11.w,
                                itemBuilder:
                                    (
                                      BuildContext productBuilderContext,
                                      int index,
                                    ) => ProductBuilder(
                                      product: productListAndLoadMoreEntity
                                          .products[index],
                                      isUserScreen: true,
                                    ),
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: productListAndLoadMoreEntity
                                    .products
                                    .length,
                              ),
                              LoadMoreCategoryProductsButton(
                                categoryLoadMoreButtonStatus:
                                    loadMoreButtonStatus!,
                                categoryId: categoryId,
                              ),
                              SizedBox(height: 8.h),
                            ],
                          ),
                        ),
                        fallback: (_) => LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Center(
                                  child: Text(
                                    "no products in ${cubit.categories.firstWhere((element) => element.categoryId == categoryId).categoryName}",
                                    style: TextStyles.font24Regular(context: context),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
              fallback: (_) => Center(
                child: Platform.isIOS
                    ? CupertinoActivityIndicator()
                    : CircularProgressIndicator(),
              ),
            );
          },
    );
  }
}

class LoadMoreCategoryProductsButton extends StatelessWidget {
  final LoadMoreButtonStatus categoryLoadMoreButtonStatus;
  final String categoryId;

  const LoadMoreCategoryProductsButton({
    super.key,
    required this.categoryId,
    required this.categoryLoadMoreButtonStatus,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    final CategoryEntity categoryEntity = cubit.categories.firstWhere(
      (element) => element.categoryId == categoryId,
    );
    if (categoryLoadMoreButtonStatus is LoadingButton) {
      return Column(
        children: [
          SizedBox(height: 8.h),
          Platform.isIOS
              ? CupertinoActivityIndicator()
              : CircularProgressIndicator(),
        ],
      );
    } else if (categoryLoadMoreButtonStatus is ShowButton) {
      final String nextPageToken =
          (categoryLoadMoreButtonStatus as ShowButton).nextPageToken;
      return Column(
        children: [
          SizedBox(height: 8.h),
          SharedButton(
            text: "Load more",
            func: () async {
              await cubit.loadMoreCategoryProducts(
                partitionId: categoryEntity.categoryPartition.partitionId,
                brandId: categoryEntity.categoryBrand.brandId!,
                categoryId: categoryId,
                nextPageToken: nextPageToken,
              );
            },
          ),
        ],
      );
    } else if (categoryLoadMoreButtonStatus is ErrorButton) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              (categoryLoadMoreButtonStatus as ErrorButton).message,
              style: TextStyles.font14Regular(context: context),
              textAlign: TextAlign.center,
            ),
            GestureDetector(
              onTap: () async {
                await cubit.loadMoreCategoryProducts(
                  partitionId: categoryEntity.categoryPartition.partitionId,
                  brandId: categoryEntity.categoryBrand.brandId!,
                  categoryId: categoryId,
                  nextPageToken: (categoryLoadMoreButtonStatus as ErrorButton)
                      .nextPageToken!,
                );
              },
              child: Icon(
                Icons.refresh,
                size: 20.r,
                color: ColorManager.themeReverseColor(context: context),
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox.shrink();
  }
}
