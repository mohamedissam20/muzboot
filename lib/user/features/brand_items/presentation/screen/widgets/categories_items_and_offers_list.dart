import 'dart:io';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/presentation/offer/offer_builder/offer_builder.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/domain/entities/offer_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/message_builder.dart';

class CategoriesItemsAndOffersList extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const CategoriesItemsAndOffersList({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 11.w, end: 11.w, bottom: 8.r),
      child: BlocSelector<BrandItemsCubit, BrandItemsStates, String>(
        selector: (BrandItemsStates state) => state.selectedCategory!,
        builder:
            (
              BuildContext listsAndLoadMoreButtonBuilderContext,
              String selectedCategory,
            ) {
              return ConditionalBuilder(
                condition: selectedCategory != cubit.offersString,
                builder: (_) {
                  final Either<Failure, ProductListAndLoadMoreEntity>
                  categoryItemsListAndButtonStatusEither =
                      cubit.categoriesProducts[selectedCategory]!;
                  return ConditionalBuilder(
                    condition: categoryItemsListAndButtonStatusEither.isLeft(),
                    builder: (_) {
                      final Failure failure =
                          categoryItemsListAndButtonStatusEither
                              .swap()
                              .getOrElse(() => throw Exception());
                      return MessageBuilder(message: failure.message);
                    },
                    fallback: (_) {
                      final ProductListAndLoadMoreEntity
                      productListAndLoadMoreEntity =
                          categoryItemsListAndButtonStatusEither.getOrElse(
                            () => throw Exception(),
                          );
                      return ConditionalBuilder(
                        condition:
                            productListAndLoadMoreEntity.products.isNotEmpty,
                        builder: (_) =>
                            BlocSelector<
                              BrandItemsCubit,
                              BrandItemsStates,
                              LoadMoreButtonStatus
                            >(
                              selector: (BrandItemsStates state) => state
                                  .categoryLoadMoreButtonsStatus[selectedCategory]!,
                              builder:
                                  (
                                    BuildContext categoryLoadMoreContext,
                                    LoadMoreButtonStatus
                                    categoryLoadMoreButtonStatus,
                                  ) {
                                    Widget loadMoreCategoryProductsButton() {
                                      if (categoryLoadMoreButtonStatus
                                          is LoadingButton) {
                                        return Column(
                                          children: [
                                            SizedBox(height: 8.h),
                                            Platform.isIOS
                                                ? CupertinoActivityIndicator()
                                                : CircularProgressIndicator(),
                                          ],
                                        );
                                      } else if (categoryLoadMoreButtonStatus
                                          is ShowButton) {
                                        return Column(
                                          children: [
                                            SizedBox(height: 8.h),
                                            SharedButton(
                                              text: "Load more",
                                              func: () async {
                                                await cubit.loadMoreCategoryProducts(
                                                  partitionId:
                                                      itemsScreenParametersEntity
                                                          .partitionId,
                                                  brandId:
                                                      itemsScreenParametersEntity
                                                          .brandEntity
                                                          .brandName,
                                                  categoryId: selectedCategory,
                                                );
                                              },
                                            ),
                                          ],
                                        );
                                      } else if (categoryLoadMoreButtonStatus
                                          is ErrorButton) {
                                        return Center(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                categoryLoadMoreButtonStatus
                                                    .message,
                                                style: TextStyles.font14Regular(
                                                  context:
                                                      categoryLoadMoreContext,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              GestureDetector(
                                                onTap: () async {
                                                  await cubit.loadMoreCategoryProducts(
                                                    partitionId:
                                                        itemsScreenParametersEntity
                                                            .partitionId,
                                                    brandId:
                                                        itemsScreenParametersEntity
                                                            .brandEntity
                                                            .brandName,
                                                    categoryId:
                                                        selectedCategory,
                                                  );
                                                },
                                                child: Icon(
                                                  Icons.refresh,
                                                  size: 20.r,
                                                  color: ColorManager.themeReverseColor(
                                                    context:
                                                        categoryLoadMoreContext,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                      return SizedBox.shrink();
                                    }

                                    return Column(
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
                                              ) => ProductBuilder(
                                                product:
                                                    productListAndLoadMoreEntity
                                                        .products[index],
                                                isUserScreen: true,
                                              ),
                                          physics:
                                              NeverScrollableScrollPhysics(),
                                          itemCount:
                                              productListAndLoadMoreEntity
                                                  .products
                                                  .length,
                                        ),
                                        loadMoreCategoryProductsButton(),
                                      ],
                                    );
                                  },
                            ),
                        fallback: (_) => SizedBox(
                          height:
                              MediaQuery.sizeOf(
                                listsAndLoadMoreButtonBuilderContext,
                              ).height -
                              250.h,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "no products in $selectedCategory",
                                style: TextStyles.font24Regular(
                                  context: listsAndLoadMoreButtonBuilderContext,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                fallback: (_) => ConditionalBuilder(
                  condition: cubit.brandOffers!.isLeft(),
                  builder: (_) {
                    final Failure failure = cubit.brandOffers!.swap().getOrElse(
                      () => throw Exception(),
                    );
                    return MessageBuilder(message: failure.message);
                  },
                  fallback: (_) {
                    final OfferListAndLoadMoreEntity
                    offerListAndLoadMoreButtonStatus = cubit.brandOffers!
                        .getOrElse(() => throw Exception());
                    return ConditionalBuilder(
                      condition:
                          offerListAndLoadMoreButtonStatus.offers.isEmpty,
                      builder: (_) =>
                          const MessageBuilder(message: "no offers yet"),
                      fallback: (_) =>
                          BlocSelector<
                            BrandItemsCubit,
                            BrandItemsStates,
                            LoadMoreButtonStatus
                          >(
                            selector: (BrandItemsStates state) =>
                                state.offersLoadMoreButtonStatus,
                            builder:
                                (
                                  BuildContext
                                  offersLoadMoreButtonBuilderContext,
                                  LoadMoreButtonStatus
                                  offersLoadMoreButtonStatus,
                                ) {
                                  Widget loadMoreBrandOffersButton() {
                                    if (offersLoadMoreButtonStatus
                                        is LoadingButton) {
                                      return Column(
                                        children: [
                                          SizedBox(height: 8.h),
                                          Platform.isIOS
                                              ? CupertinoActivityIndicator()
                                              : CircularProgressIndicator(),
                                        ],
                                      );
                                    } else if (offersLoadMoreButtonStatus
                                        is ShowButton) {
                                      return Column(
                                        children: [
                                          SizedBox(height: 8.h),
                                          SharedButton(
                                            text: "Load more",
                                            func: () async {
                                              await cubit.loadMoreBrandOffers(
                                                partitionId:
                                                    itemsScreenParametersEntity
                                                        .partitionId,
                                                brandId:
                                                    itemsScreenParametersEntity
                                                        .brandEntity
                                                        .brandName,
                                              );
                                            },
                                          ),
                                        ],
                                      );
                                    } else if (offersLoadMoreButtonStatus
                                        is ErrorButton) {
                                      return Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              offersLoadMoreButtonStatus
                                                  .message,
                                              style: TextStyles.font14Regular(
                                                context:
                                                    offersLoadMoreButtonBuilderContext,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            GestureDetector(
                                              onTap: () async {
                                                await cubit.loadMoreBrandOffers(
                                                  partitionId:
                                                      itemsScreenParametersEntity
                                                          .partitionId,
                                                  brandId:
                                                      itemsScreenParametersEntity
                                                          .brandEntity
                                                          .brandName,
                                                );
                                              },
                                              child: Icon(
                                                Icons.refresh,
                                                size: 20.r,
                                                color: ColorManager.themeReverseColor(
                                                  context:
                                                      offersLoadMoreButtonBuilderContext,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    return SizedBox.shrink();
                                  }

                                  return Column(
                                    children: [
                                      MasonryGridView.count(
                                        padding: EdgeInsets.zero,
                                        shrinkWrap: true,
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 8.r,
                                        crossAxisSpacing: 11.w,
                                        itemBuilder:
                                            (
                                              BuildContext offerBuilderContext,
                                              int index,
                                            ) => OfferBuilder(
                                              offer:
                                                  offerListAndLoadMoreButtonStatus
                                                      .offers[index],
                                              isUserScreen: true,
                                            ),
                                        physics: NeverScrollableScrollPhysics(),
                                        itemCount:
                                            offerListAndLoadMoreButtonStatus
                                                .offers
                                                .length,
                                      ),
                                      loadMoreBrandOffersButton(),
                                    ],
                                  );
                                },
                          ),
                    );
                  },
                ),
              );
            },
      ),
    );
  }
}
