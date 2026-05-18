import 'dart:io';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/presentation/offer/offer_builder/offer_builder.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/initializing_list_failure.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/refresh_indicator.dart';

class BrandOffersListAndLoadMoreButton extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const BrandOffersListAndLoadMoreButton({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return BlocSelector<
      BrandItemsCubit,
      BrandItemsStates,
      LoadMoreButtonStatus
    >(
      selector: (BrandItemsStates state) => state.offersLoadMoreButtonStatus,
      builder:
          (
            BuildContext offersLoadMoreButtonBuilderContext,
            LoadMoreButtonStatus offersLoadMoreButtonStatus,
          ) {
            return ConditionalBuilder(
              condition: cubit.brandOffers != null,
              builder: (_) => ConditionalBuilder(
                condition: cubit.brandOffers!.isLeft(),
                builder: (_) {
                  final Failure failure = cubit.brandOffers!.swap().getOrElse(
                    () => throw Exception(),
                  );
                  return SizedBox.expand(
                    child: InitializingListFailure(
                      failure: failure,
                      categoryId: cubit.offersString,
                      itemsScreenParametersEntity: itemsScreenParametersEntity,
                    ),
                  );
                },
                fallback: (_) {
                  final List<dynamic> offers = cubit.brandOffers!
                      .getOrElse(() => throw Exception())
                      .offers;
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
                        categoryId: cubit.offersString,
                      );
                    },
                    child: ConditionalBuilder(
                      condition: offers.isEmpty,
                      builder: (_) => LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Center(
                                child: Text(
                                  "no offers yet",
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      fallback: (_) => SingleChildScrollView(
                        controller: cubit.categoryScrollControllers[cubit.offersString],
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
                                    BuildContext offerBuilderContext,
                                    int index,
                                  ) {
                                    if (offers[index] is FetchOfferFailure) {
                                      FetchOfferFailure fetchOfferFailure =
                                          offers[index];
                                      return Container(
                                        width: 30,
                                        height: 50,
                                        color: Colors.green,
                                        child: Center(
                                          child: Text(
                                            "${fetchOfferFailure.offerEntity.offerName} is currently unavailable",
                                            textAlign: TextAlign.center,
                                            style: TextStyles.font16Regular(
                                              context: context,
                                            ),
                                          ),
                                        ),
                                      );
                                    } else {
                                      return OfferBuilder(
                                        offer: offers[index],
                                        isUserScreen: true,
                                      );
                                    }
                                  },
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: offers.length,
                            ),
                            LoadMoreBrandOffersButton(
                              itemsScreenParametersEntity:
                                  itemsScreenParametersEntity,
                              offersLoadMoreButtonStatus:
                                  offersLoadMoreButtonStatus,
                            ),
                            SizedBox(height: 8.h),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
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

class LoadMoreBrandOffersButton extends StatelessWidget {
  final LoadMoreButtonStatus offersLoadMoreButtonStatus;
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const LoadMoreBrandOffersButton({
    super.key,
    required this.offersLoadMoreButtonStatus,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    if (offersLoadMoreButtonStatus is LoadingButton) {
      return Column(
        children: [
          SizedBox(height: 8.h),
          Platform.isIOS
              ? CupertinoActivityIndicator()
              : CircularProgressIndicator(),
        ],
      );
    } else if (offersLoadMoreButtonStatus is ShowButton) {
      final String nextPageToken =
          (offersLoadMoreButtonStatus as ShowButton).nextPageToken;
      return Column(
        children: [
          SizedBox(height: 8.h),
          SharedButton(
            text: "Load more",
            func: () async {
              await cubit.loadMoreBrandOffers(
                partitionId: itemsScreenParametersEntity.partitionId,
                brandId: itemsScreenParametersEntity.brandEntity.brandId!,
                nextPageToken: nextPageToken,
              );
            },
          ),
        ],
      );
    } else if (offersLoadMoreButtonStatus is ErrorButton) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              (offersLoadMoreButtonStatus as ErrorButton).message,
              style: TextStyles.font14Regular(context: context),
              textAlign: TextAlign.center,
            ),
            GestureDetector(
              onTap: () async {
                await cubit.loadMoreBrandOffers(
                  partitionId: itemsScreenParametersEntity.partitionId,
                  brandId: itemsScreenParametersEntity.brandEntity.brandId!,
                  nextPageToken: (offersLoadMoreButtonStatus as ErrorButton)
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
