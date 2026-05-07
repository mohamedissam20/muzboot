import 'dart:io';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/features/brand_items/domain/entities/items_screen_parameters_entity.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../../../core/utils/app_constants.dart';
import '../../../../core/text_form_fields/shared_field_components.dart';
import '../../../../core/utils/color_manager.dart';
import '../../../../core/features/item/presentation/offer/offer_builder/offer_builder.dart';
import '../../../../core/features/item/presentation/product/product_builder/product_builder.dart';

class SearchModel extends Equatable {
  final String? searchWord;
  final List<RealValuesAbstractClass>? searchedItems;

  const SearchModel({required this.searchWord, required this.searchedItems});

  @override
  List<Object?> get props => [searchWord, searchedItems];
}

class BrandItemsScreen extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const BrandItemsScreen({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext navigationContext) {
    BrandItemsCubit cubit = navigationContext.read<BrandItemsCubit>();

    return Scaffold(
      appBar: AppBar(
        leading: BlocSelector<BrandItemsCubit, BrandItemsStates, bool>(
          selector: (BrandItemsStates state) => state.isSearchState,
          builder: (BuildContext backButtonContext, bool isSearchState) {
            return IconButton(
              onPressed: () {
                if (isSearchState) {
                  cubit.cancelSearchState();
                } else {
                  navigationContext.pop();
                }
              },
              padding: EdgeInsetsDirectional.zero,
              icon: Icon(
                Icons.arrow_back_ios,
                size: 24.r,
                color: ColorManager.themeReverseColor(
                  context: backButtonContext,
                ),
              ),
            );
          },
        ),
        title: IfTextBigThenSlide(
          text: itemsScreenParametersEntity.brandEntity.brandName,
          textStyle: TextStyles.font24SemiBold(context: navigationContext)
              .copyWith(
                color: ColorManager.appMainColor(context: navigationContext),
              ),
          ifTextIsNotBig: TextPositionIfNotSliding.center,
        ),
      ),
      body: AfterLoadingCustomWidget<BrandItemsCubit, BrandItemsStates>(
        selector: (BrandItemsStates state) => state.loadingState,
        refreshFunction: () async {
          await cubit.getCategories(
            partitionId: itemsScreenParametersEntity.partitionId,
            brandEntity: itemsScreenParametersEntity.brandEntity,
          );
        },
        builder: (_) => BlocSelector<BrandItemsCubit, BrandItemsStates, bool>(
          selector: (BrandItemsStates state) => state.isSearchState,
          builder: (BuildContext screenContext, bool isSearchState) {
            return WillPopScope(
              onWillPop: () async {
                if (isSearchState) {
                  cubit.cancelSearchState();
                } else {
                  navigationContext.pop();
                }
                return false;
              },
              child: ConditionalBuilder(
                condition: cubit.categories.isNotEmpty,
                builder: (_) => RefreshIndicator(
                  onRefresh: () async {
                    FocusScope.of(screenContext).unfocus();
                    cubit.cancelSearchState();
                    await cubit.getCategories(
                      partitionId: itemsScreenParametersEntity.partitionId,
                      brandEntity: itemsScreenParametersEntity.brandEntity,
                    );
                  },
                  child: SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: 8.r,
                            end: 8.r,
                            top: 8.r,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  textAlignVertical: TextAlignVertical.center,
                                  enabled: true,
                                  style: TextStyles.font14Regular(
                                    context: screenContext,
                                  ),
                                  cursorColor: ColorManager.appMainColor(
                                    context: screenContext,
                                  ),
                                  keyboardType: TextInputType.text,
                                  onChanged: (value) {
                                    cubit.searchHandle(text: value.trim());
                                  },
                                  onTap: () {
                                    cubit.searchState();
                                  },
                                  controller: cubit.controller,
                                  autofocus: false,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    filled: true,
                                    isCollapsed: true,
                                    fillColor:
                                        SharedFieldComponents.formFieldFillColor(
                                          isEnabled: true,
                                          context: screenContext,
                                        ),
                                    enabledBorder:
                                        SharedFieldComponents.enableBorder(
                                          context: screenContext,
                                          isValidField: true,
                                        ),
                                    focusedBorder:
                                        SharedFieldComponents.focusedBorder(
                                          context: screenContext,
                                          isValidField: true,
                                        ),
                                    border: SharedFieldComponents.border(),
                                    disabledBorder:
                                        SharedFieldComponents.disabledBorder(
                                          context: screenContext,
                                        ),
                                    prefixIconConstraints: BoxConstraints(
                                      minHeight: AppConstants
                                          .formFieldsAndButtonsHeight,
                                      maxHeight: AppConstants
                                          .formFieldsAndButtonsHeight,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: ColorManager.grey(
                                        context: screenContext,
                                      ),
                                      size: 16.r,
                                    ),
                                    labelText: 'Search items...',
                                    labelStyle: TextStyles.font14Regular(
                                      context: screenContext,
                                    ),
                                  ),
                                ),
                              ),
                              if (isSearchState)
                                Padding(
                                  padding: EdgeInsets.all(8.0.r),
                                  child: GestureDetector(
                                    onTap: () {
                                      cubit.cancelSearchState();
                                    },
                                    child: Text(
                                      'Cancel',
                                      style: TextStyles.font15Regular(
                                        context: screenContext,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (isSearchState) SizedBox(height: 8.h),
                        ConditionalBuilder(
                          condition: isSearchState,
                          builder: (_) => AfterLoadingCustomWidget<BrandItemsCubit, BrandItemsStates>(
                            selector: (BrandItemsStates state) =>
                                state.loadingSearchState,
                            refreshFunction: () async {
                              cubit.searchHandle(
                                text: cubit.controller.text.trim(),
                              );
                            },
                            builder: (_) => BlocSelector<BrandItemsCubit, BrandItemsStates, SearchModel>(
                              selector: (BrandItemsStates state) => SearchModel(
                                searchWord: state.searchWord,
                                searchedItems: state.searchedItems,
                              ),
                              builder: (BuildContext searchContext, SearchModel searchModel) {
                                return ConditionalBuilder(
                                  condition: searchModel.searchedItems!.isEmpty,
                                  builder: (_) => Padding(
                                    padding: EdgeInsets.all(8.r),
                                    child: SizedBox(
                                      height:
                                          MediaQuery.sizeOf(
                                            screenContext,
                                          ).height -
                                          250.h,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            searchModel.searchWord!,
                                            style:
                                                TextStyles.font24Regular(
                                                  context: screenContext,
                                                ).copyWith(
                                                  color: ColorManager.grey(
                                                    context: screenContext,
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
                                          (
                                            BuildContext productBuilderContext,
                                            int index,
                                          ) {
                                            if (searchModel
                                                    .searchedItems![index]
                                                is ProductWithRealValues) {
                                              final ProductWithRealValues
                                              product =
                                                  searchModel
                                                          .searchedItems![index]
                                                      as ProductWithRealValues;
                                              return ProductBuilder(
                                                product: product,
                                                isUserScreen: true,
                                              );
                                            } else if (searchModel
                                                    .searchedItems![index]
                                                is OfferWithRealProductsValues) {
                                              final OfferWithRealProductsValues
                                              offer =
                                                  searchModel
                                                          .searchedItems![index]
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
                                      itemCount:
                                          searchModel.searchedItems!.length,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          fallback: (_) => Column(
                            children: [
                              SizedBox(
                                height: 66.r,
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
                                                  cubit.offersString,
                                                );
                                              },
                                              child:
                                                  BlocSelector<
                                                    BrandItemsCubit,
                                                    BrandItemsStates,
                                                    bool
                                                  >(
                                                    selector:
                                                        (
                                                          BrandItemsStates
                                                          state,
                                                        ) =>
                                                            state
                                                                .selectedCategory ==
                                                            cubit.offersString,
                                                    builder:
                                                        (
                                                          BuildContext
                                                          offerCategoryContext,
                                                          bool
                                                          isOfferCategorySelected,
                                                        ) {
                                                          return AnimatedContainer(
                                                            duration: Duration(
                                                              milliseconds: 300,
                                                            ),
                                                            height: 50.r,
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  isOfferCategorySelected
                                                                  ? ColorManager.appMainColor(
                                                                      context:
                                                                          offerCategoryContext,
                                                                    )
                                                                  : ColorManager.appMainColorReverse(
                                                                      context:
                                                                          offerCategoryContext,
                                                                    ),
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    25.r,
                                                                  ),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
                                                                        0.05,
                                                                      ),
                                                                  blurRadius:
                                                                      6.r,
                                                                  offset:
                                                                      Offset(
                                                                        0,
                                                                        3.r,
                                                                      ),
                                                                ),
                                                              ],
                                                            ),
                                                            clipBehavior: Clip
                                                                .antiAliasWithSaveLayer,
                                                            padding:
                                                                EdgeInsets.all(
                                                                  8.0.r,
                                                                ),
                                                            child: Center(
                                                              child: Text(
                                                                "Offers",
                                                                style:
                                                                    TextStyles.font20Regular(
                                                                      context:
                                                                          offerCategoryContext,
                                                                    ).copyWith(
                                                                      color:
                                                                          isOfferCategorySelected
                                                                          ? ColorManager.themeSameColor(
                                                                              context: offerCategoryContext,
                                                                            )
                                                                          : ColorManager.themeReverseColor(
                                                                              context: offerCategoryContext,
                                                                            ),
                                                                      fontWeight:
                                                                          isOfferCategorySelected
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
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              scrollDirection: Axis.horizontal,
                                              itemBuilder: (_, index) =>
                                                  BlocSelector<
                                                    BrandItemsCubit,
                                                    BrandItemsStates,
                                                    String?
                                                  >(
                                                    selector:
                                                        (
                                                          BrandItemsStates
                                                          state,
                                                        ) =>
                                                            state
                                                                .selectedCategory ??
                                                            "",
                                                    builder:
                                                        (
                                                          BuildContext
                                                          categoriesContext,
                                                          String?
                                                          selectedCategory,
                                                        ) {
                                                          return GestureDetector(
                                                            onTap: () {
                                                              cubit.selectCategory(
                                                                cubit
                                                                    .categories[index]
                                                                    .categoryName,
                                                              );
                                                            },
                                                            child: Center(
                                                              child: AnimatedContainer(
                                                                duration: Duration(
                                                                  milliseconds:
                                                                      300,
                                                                ),
                                                                decoration: BoxDecoration(
                                                                  color:
                                                                      selectedCategory ==
                                                                          cubit
                                                                              .categories[index].categoryName
                                                                      ? ColorManager.appMainColor(
                                                                          context:
                                                                              categoriesContext,
                                                                        )
                                                                      : ColorManager.appMainColorReverse(
                                                                          context:
                                                                              categoriesContext,
                                                                        ),
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        25.r,
                                                                      ),
                                                                  boxShadow: [
                                                                    BoxShadow(
                                                                      color: Colors
                                                                          .black
                                                                          .withOpacity(
                                                                            0.05,
                                                                          ),
                                                                      blurRadius:
                                                                          6.r,
                                                                      offset:
                                                                          Offset(
                                                                            0,
                                                                            3.r,
                                                                          ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                height: 50.r,
                                                                clipBehavior: Clip
                                                                    .antiAliasWithSaveLayer,
                                                                padding:
                                                                    EdgeInsets.all(
                                                                      8.0.r,
                                                                    ),
                                                                child: Center(
                                                                  child: Text(
                                                                    cubit
                                                                        .categories[index]
                                                                        .categoryName,
                                                                    style:
                                                                        TextStyles.font20Regular(
                                                                          context:
                                                                              categoriesContext,
                                                                        ).copyWith(
                                                                          color:
                                                                              selectedCategory ==
                                                                                  cubit.categories[index].categoryName
                                                                              ? ColorManager.themeSameColor(
                                                                                  context: categoriesContext,
                                                                                )
                                                                              : ColorManager.themeReverseColor(
                                                                                  context: categoriesContext,
                                                                                ),
                                                                          fontWeight:
                                                                              selectedCategory ==
                                                                                  cubit.categories[index].categoryName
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
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(width: 8.r),
                                              itemCount:
                                                  cubit.categories.length,
                                            ),
                                            SizedBox(width: 8.r),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: 11.w,
                                  end: 11.w,
                                  bottom: 8.r,
                                ),
                                child: BlocSelector<BrandItemsCubit, BrandItemsStates, String>(
                                  selector: (BrandItemsStates state) =>
                                      state.selectedCategory ?? "",
                                  builder:
                                      (
                                        BuildContext
                                        listsAndLoadMoreButtonBuilderContext,
                                        String selectedCategory,
                                      ) {
                                        return ConditionalBuilder(
                                          condition:
                                              selectedCategory !=
                                              cubit.offersString,
                                          builder: (_) => ConditionalBuilder(
                                            condition: (cubit
                                                .categoriesProducts[selectedCategory]??[])
                                                .isNotEmpty,
                                            builder: (_) =>
                                                BlocSelector<
                                                  BrandItemsCubit,
                                                  BrandItemsStates,
                                                  LoadMoreButtonStatus
                                                >(
                                                  selector:
                                                      (
                                                        BrandItemsStates state,
                                                      ) =>
                                                          state
                                                              .categoryLoadMoreButtonsStatus[selectedCategory] ??
                                                          HideButton(),
                                                  builder:
                                                      (
                                                        BuildContext
                                                        categoryLoadMoreContext,
                                                        LoadMoreButtonStatus
                                                        categoryLoadMoreButtonStatus,
                                                      ) {
                                                        Widget
                                                        loadMoreCategoryProductsButton() {
                                                          if (categoryLoadMoreButtonStatus
                                                              is LoadingButton) {
                                                            return Column(
                                                              children: [
                                                                SizedBox(
                                                                  height: 8.h,
                                                                ),
                                                                Platform.isIOS
                                                                    ? CupertinoActivityIndicator()
                                                                    : CircularProgressIndicator(),
                                                              ],
                                                            );
                                                          } else if (categoryLoadMoreButtonStatus
                                                              is ShowButton) {
                                                            return Column(
                                                              children: [
                                                                SizedBox(
                                                                  height: 8.h,
                                                                ),
                                                                SharedButton(
                                                                  text:
                                                                      "Load more",
                                                                  func: () async {
                                                                    await cubit.loadMoreCategoryProducts(
                                                                      partitionId:
                                                                          itemsScreenParametersEntity
                                                                              .partitionId,
                                                                      brandId: itemsScreenParametersEntity
                                                                          .brandEntity
                                                                          .brandName,
                                                                      categoryId:
                                                                          selectedCategory,
                                                                    );
                                                                  },
                                                                ),
                                                              ],
                                                            );
                                                          } else if (categoryLoadMoreButtonStatus
                                                              is ErrorButton) {
                                                            return Center(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  Text(
                                                                    categoryLoadMoreButtonStatus
                                                                        .message,
                                                                    style: TextStyles.font14Regular(
                                                                      context:
                                                                          categoryLoadMoreContext,
                                                                    ),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                  ),
                                                                  GestureDetector(
                                                                    onTap: () async {
                                                                      await cubit.loadMoreCategoryProducts(
                                                                        partitionId:
                                                                            itemsScreenParametersEntity.partitionId,
                                                                        brandId: itemsScreenParametersEntity
                                                                            .brandEntity
                                                                            .brandName,
                                                                        categoryId:
                                                                            selectedCategory,
                                                                      );
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .refresh,
                                                                      size:
                                                                          20.r,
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
                                                              padding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              shrinkWrap: true,
                                                              crossAxisCount: 2,
                                                              mainAxisSpacing:
                                                                  8.r,
                                                              crossAxisSpacing:
                                                                  11.w,
                                                              itemBuilder:
                                                                  (
                                                                    BuildContext
                                                                    productBuilderContext,
                                                                    int index,
                                                                  ) => ProductBuilder(
                                                                    product: cubit
                                                                        .categoriesProducts[selectedCategory]![index],
                                                                    isUserScreen:
                                                                        true,
                                                                  ),
                                                              physics:
                                                                  NeverScrollableScrollPhysics(),
                                                              itemCount: cubit
                                                                  .categoriesProducts[selectedCategory]!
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
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "no products in $selectedCategory",
                                                    style: TextStyles.font24Regular(
                                                      context:
                                                          listsAndLoadMoreButtonBuilderContext,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          fallback: (_) => ConditionalBuilder(
                                            condition:
                                                cubit.brandOffers.isNotEmpty,
                                            builder: (_) =>
                                                BlocSelector<
                                                  BrandItemsCubit,
                                                  BrandItemsStates,
                                                  LoadMoreButtonStatus
                                                >(
                                                  selector:
                                                      (
                                                        BrandItemsStates state,
                                                      ) => state
                                                          .offersLoadMoreButtonStatus,
                                                  builder:
                                                      (
                                                        BuildContext
                                                        offersLoadMoreButtonBuilderContext,
                                                        LoadMoreButtonStatus
                                                        offersLoadMoreButtonStatus,
                                                      ) {
                                                        Widget
                                                        loadMoreBrandOffersButton() {
                                                          if (offersLoadMoreButtonStatus
                                                              is LoadingButton) {
                                                            return Column(
                                                              children: [
                                                                SizedBox(
                                                                  height: 8.h,
                                                                ),
                                                                Platform.isIOS
                                                                    ? CupertinoActivityIndicator()
                                                                    : CircularProgressIndicator(),
                                                              ],
                                                            );
                                                          } else if (offersLoadMoreButtonStatus
                                                              is ShowButton) {
                                                            return Column(
                                                              children: [
                                                                SizedBox(
                                                                  height: 8.h,
                                                                ),
                                                                SharedButton(
                                                                  text:
                                                                      "Load more",
                                                                  func: () async {
                                                                    await cubit.loadMoreBrandOffers(
                                                                      partitionId:
                                                                          itemsScreenParametersEntity
                                                                              .partitionId,
                                                                      brandId: itemsScreenParametersEntity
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
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  Text(
                                                                    offersLoadMoreButtonStatus
                                                                        .message,
                                                                    style: TextStyles.font14Regular(
                                                                      context:
                                                                          offersLoadMoreButtonBuilderContext,
                                                                    ),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                  ),
                                                                  GestureDetector(
                                                                    onTap: () async {
                                                                      await cubit.loadMoreBrandOffers(
                                                                        partitionId:
                                                                            itemsScreenParametersEntity.partitionId,
                                                                        brandId: itemsScreenParametersEntity
                                                                            .brandEntity
                                                                            .brandName,
                                                                      );
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .refresh,
                                                                      size:
                                                                          20.r,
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
                                                              padding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              shrinkWrap: true,
                                                              crossAxisCount: 2,
                                                              mainAxisSpacing:
                                                                  8.r,
                                                              crossAxisSpacing:
                                                                  11.w,
                                                              itemBuilder:
                                                                  (
                                                                    BuildContext
                                                                    offerBuilderContext,
                                                                    int index,
                                                                  ) => OfferBuilder(
                                                                    offer: cubit
                                                                        .brandOffers[index],
                                                                    isUserScreen:
                                                                        true,
                                                                  ),
                                                              physics:
                                                                  NeverScrollableScrollPhysics(),
                                                              itemCount: cubit
                                                                  .brandOffers
                                                                  .length,
                                                            ),
                                                            loadMoreBrandOffersButton(),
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
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "no offers yet",
                                                    style:
                                                        TextStyles.font24Regular(
                                                          context:
                                                              listsAndLoadMoreButtonBuilderContext,
                                                        ).copyWith(
                                                          color: ColorManager.grey(
                                                            context:
                                                                listsAndLoadMoreButtonBuilderContext,
                                                          ),
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                fallback: (_) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "No categories yet",
                            style:
                                TextStyles.font24Regular(
                                  context: screenContext,
                                ).copyWith(
                                  color: ColorManager.grey(
                                    context: screenContext,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
