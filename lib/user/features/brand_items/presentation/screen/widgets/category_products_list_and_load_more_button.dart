import 'dart:io';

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

class CategoryProductsListAndLoadMoreButton extends StatelessWidget {
  final String categoryId;
  const CategoryProductsListAndLoadMoreButton({
    super.key,
    required this.categoryId,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return BlocSelector<
      BrandItemsCubit,
      BrandItemsStates,
      LoadMoreButtonStatus
    >(
      selector: (BrandItemsStates state) =>
          state.categoryLoadMoreButtonsStatus[categoryId]!,
      builder:
          (
            BuildContext categoryLoadMoreContext,
            LoadMoreButtonStatus loadMoreButtonStatus,
          ) {
            final Either<Failure, ProductListAndLoadMoreEntity>
            categoryItemsListAndButtonStatusEither =
                cubit.categoriesProducts[categoryId]!;
            final ProductListAndLoadMoreEntity productListAndLoadMoreEntity =
                categoryItemsListAndButtonStatusEither.getOrElse(
                  () => throw Exception(),
                );
            return Column(
              children: [
                MasonryGridView.count(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  mainAxisSpacing: 8.r,
                  crossAxisSpacing: 11.w,
                  itemBuilder:
                      (BuildContext productBuilderContext, int index) =>
                          ProductBuilder(
                            product:
                                productListAndLoadMoreEntity.products[index],
                            isUserScreen: true,
                          ),
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: productListAndLoadMoreEntity.products.length,
                ),
                LoadMoreCategoryProductsButton(
                  categoryLoadMoreButtonStatus: loadMoreButtonStatus,
                  categoryId: categoryId,
                ),
              ],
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
      final String nextPageToken = (categoryLoadMoreButtonStatus as ShowButton).nextPageToken;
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
                  nextPageToken: (categoryLoadMoreButtonStatus as ErrorButton).nextPageToken,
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
