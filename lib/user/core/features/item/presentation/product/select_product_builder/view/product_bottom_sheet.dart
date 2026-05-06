import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../../domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../../../../domain/entities/offer_entities/product_address_headers_entity.dart';
import '../../../../../../router/routes.dart';
import '../../../../../../utils/color_manager.dart';
import '../../../../../../utils/text_styles.dart';
import '../../../../../../components/if_text_big_then_slide.dart';
import '../../../../../../components/shared_button.dart';
import '../../../../domain/entities/product_entities/product_with_real_values.dart';
import '../../../../../../text_form_fields/notes_or_description_text_field.dart';
import '../../../../../../utils/contains_arabic.dart';
import '../../../../../app_cubit/controller/app_cubit.dart';
import '../../../../../app_cubit/controller/app_states.dart';
import '../../../../domain/entities/review/reviews_entity.dart';
import '../../../widgets/image_arrows.dart';
import '../controller/select_product_cubit.dart';
import '../controller/select_product_states.dart';
import 'package:shopping/user/injection_container.dart' as di;

mixin ProductBottomSheetMixin {
  void selectProduct({
    required BuildContext pageContext,
    required ProductWithRealValues product,
  }) {
    showModalBottomSheet(
      enableDrag: false,
      useRootNavigator: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10.r),
          topRight: Radius.circular(10.r),
        ),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      context: pageContext,
      isScrollControlled: true,
      builder: (BuildContext bottomSheetBuilderContext) {
        return BlocProvider(
          create: (_) =>
              di.sl<SelectProductCubit>()
                ..start(product.productEntity.productPrice.toDouble()),
          child: BlocListener<SelectProductCubit, SelectProductStates>(
            listener:
                (
                  BuildContext listenerContext,
                  SelectProductStates listenerState,
                ) {
                  if (listenerState is FinishSubmittingProduct) {
                    Navigator.pop(bottomSheetBuilderContext);
                    if (listenerState.anyCartChanges == true) {
                      ScaffoldMessenger.of(pageContext).showSnackBar(
                        SnackBar(
                          backgroundColor: ColorManager.appMainColor(
                            context: listenerContext,
                          ),
                          content: Row(
                            children: [
                              Icon(
                                Icons.add_shopping_cart,
                                color: ColorManager.themeReverseColor(
                                  context: listenerContext,
                                ),
                                size: 20.r,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Successfully Added',
                                style:
                                    TextStyles.font20Regular(
                                      context: listenerContext,
                                    ).copyWith(
                                      color: ColorManager.themeReverseColor(
                                        context: listenerContext,
                                      ),
                                    ),
                              ),
                              Spacer(),
                              GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(
                                    pageContext,
                                  ).clearSnackBars();
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      'Cart',
                                      style:
                                          TextStyles.font20Regular(
                                            context: listenerContext,
                                          ).copyWith(
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context: listenerContext,
                                                ),
                                          ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: ColorManager.themeReverseColor(
                                        context: listenerContext,
                                      ),
                                      size: 20.r,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  }
                },
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(
                  bottomSheetBuilderContext,
                ).viewInsets.bottom,
              ),
              child: FractionallySizedBox(
                heightFactor: 0.8,
                child: Container(
                  color: ColorManager.backgroundColor(
                    context: bottomSheetBuilderContext,
                  ),
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(
                              height:
                                  MediaQuery.sizeOf(
                                    bottomSheetBuilderContext,
                                  ).height *
                                  0.8 *
                                  .6,
                              width:
                                  MediaQuery.sizeOf(
                                    bottomSheetBuilderContext,
                                  ).height *
                                  0.8 *
                                  .6,
                              child: Stack(
                                children: [
                                  Builder(
                                    builder: (BuildContext context) {
                                      final SelectProductCubit cubit =
                                          SelectProductCubit.get(context);
                                      return PageView.builder(
                                        controller: cubit.pageController,
                                        onPageChanged: (pageIndex) {
                                          cubit.selectImage(pageIndex);
                                        },
                                        itemBuilder: (context, index) => CachedNetworkImage(
                                          imageUrl: product
                                              .productEntity
                                              .productImages![index],
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Center(
                                            child: Platform.isIOS
                                                ? CupertinoActivityIndicator()
                                                : CircularProgressIndicator(),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  size: 25.r,
                                                  color: ColorManager.grey(
                                                    context:
                                                        bottomSheetBuilderContext,
                                                  ),
                                                ),
                                              ),
                                        ),
                                        itemCount: product
                                            .productEntity
                                            .productImages!
                                            .length,
                                      );
                                    },
                                  ),
                                  ConditionalBuilder(
                                    condition:
                                        product
                                            .productEntity
                                            .productImages!
                                            .length >
                                        1,
                                    builder: (BuildContext con) =>
                                        ProductImageNavigator(
                                          controller: SelectProductCubit.get(
                                            con,
                                          ).pageController,
                                          totalImages: product
                                              .productEntity
                                              .productImages!
                                              .length,
                                          onImageSelected:
                                              SelectProductCubit.get(
                                                con,
                                              ).selectImage,
                                        ),
                                    fallback: (_) => SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(10.0.r),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  IfTextBigThenSlide(
                                    text: product.productEntity.productName,
                                    textStyle: TextStyles.font25Bold(
                                      context: bottomSheetBuilderContext,
                                    ),
                                    ifTextIsNotBig:
                                        TextPositionIfNotSliding.notCenter,
                                  ),
                                  SizedBox(height: 8.r),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          product
                                                  .productEntity
                                                  .productDescription ??
                                              "No Description",
                                          maxLines: 200,
                                          overflow: TextOverflow.ellipsis,
                                          textDirection:
                                              containsArabic(
                                                product
                                                        .productEntity
                                                        .productDescription ??
                                                    "No Description",
                                              )
                                              ? TextDirection.rtl
                                              : TextDirection.ltr,
                                          style:
                                              TextStyles.font19Regular(
                                                context:
                                                    bottomSheetBuilderContext,
                                              ).copyWith(
                                                color: ColorManager.grey(
                                                  context:
                                                      bottomSheetBuilderContext,
                                                ),
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8.r),
                                  if (product
                                      .productEntity
                                      .productSpecifies
                                      .isNotEmpty)
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemBuilder: (context, index) {
                                        final specificsKeys = product
                                            .productEntity
                                            .productSpecifies
                                            .keys
                                            .toList();
                                        final key = specificsKeys[index];
                                        final options = product
                                            .productEntity
                                            .productSpecifies[key]!;

                                        return Column(
                                          crossAxisAlignment:
                                              containsArabic(key)
                                              ? CrossAxisAlignment.end
                                              : CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "$key :",
                                              style: TextStyles.font18SemiBold(
                                                context: context,
                                              ),
                                            ),
                                            SizedBox(height: 8.r),
                                            Wrap(
                                              spacing: 10.r,
                                              runSpacing: 10.r,
                                              children: List.generate(options.length, (
                                                index2,
                                              ) {
                                                return BlocSelector<
                                                  SelectProductCubit,
                                                  SelectProductStates,
                                                  ({
                                                    Map<String, int>
                                                    selectedSpecifies,
                                                    bool startLoading,
                                                  })
                                                >(
                                                  selector:
                                                      (
                                                        SelectProductStates
                                                        state,
                                                      ) => (
                                                        selectedSpecifies: state
                                                            .selectedSpecifies,
                                                        startLoading:
                                                            state.startLoading,
                                                      ),
                                                  builder:
                                                      (
                                                        BuildContext
                                                        specifiesBuilderContext,
                                                        ({
                                                          Map<String, int>
                                                          selectedSpecifies,
                                                          bool startLoading,
                                                        })
                                                        specifiesModel,
                                                      ) {
                                                        final bool isSelected =
                                                            specifiesModel
                                                                .selectedSpecifies[key] ==
                                                            index2;
                                                        return GestureDetector(
                                                          onTap:
                                                              specifiesModel
                                                                  .startLoading
                                                              ? null
                                                              : () =>
                                                                    SelectProductCubit.get(
                                                                      context,
                                                                    ).selectSpecifyOption(
                                                                      specify:
                                                                          key,
                                                                      optionIndex:
                                                                          index2,
                                                                    ),
                                                          child: AnimatedContainer(
                                                            duration: Duration(
                                                              milliseconds: 250,
                                                            ),
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      16.r,
                                                                  vertical:
                                                                      10.r,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color: isSelected
                                                                  ? ColorManager.appMainColor(
                                                                      context:
                                                                          bottomSheetBuilderContext,
                                                                    )
                                                                  : ColorManager.appMainColorReverse(
                                                                      context:
                                                                          bottomSheetBuilderContext,
                                                                    ),
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    30.r,
                                                                  ),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Colors
                                                                      .black
                                                                      .withValues(
                                                                        alpha:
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
                                                            child: Text(
                                                              options[index2],
                                                              style: TextStyles.font16Regular(context: context).copyWith(
                                                                color:
                                                                    isSelected
                                                                    ? ColorManager.themeSameColor(
                                                                        context:
                                                                            bottomSheetBuilderContext,
                                                                      )
                                                                    : ColorManager.themeReverseColor(
                                                                        context:
                                                                            bottomSheetBuilderContext,
                                                                      ),
                                                                fontWeight:
                                                                    isSelected
                                                                    ? FontWeight
                                                                          .bold
                                                                    : FontWeight
                                                                          .normal,
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                );
                                              }),
                                            ),
                                          ],
                                        );
                                      },
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 16),
                                      itemCount: product
                                          .productEntity
                                          .productSpecifies
                                          .keys
                                          .length,
                                    ),
                                  if (product
                                      .productEntity
                                      .productSpecifies
                                      .isNotEmpty)
                                    SizedBox(height: 8.r),
                                  if (product
                                      .productEntity
                                      .productAdditions
                                      .isNotEmpty)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Additions :",
                                          style: TextStyles.font18SemiBold(
                                            context: bottomSheetBuilderContext,
                                          ),
                                        ),
                                        SizedBox(height: 8.r),
                                        Wrap(
                                          spacing: 10.r,
                                          runSpacing: 10.r,
                                          children: List.generate(
                                            product
                                                .productEntity
                                                .productAdditions
                                                .keys
                                                .toList()
                                                .length,
                                            (index) {
                                              final key = product
                                                  .productEntity
                                                  .productAdditions
                                                  .keys
                                                  .toList()[index];
                                              final price = product
                                                  .productEntity
                                                  .productAdditions[key]!;
                                              return BlocSelector<
                                                SelectProductCubit,
                                                SelectProductStates,
                                                ({
                                                  List<String>
                                                  selectedAdditions,
                                                  bool startLoading,
                                                })
                                              >(
                                                selector: (state) => (
                                                  selectedAdditions:
                                                      state.selectedAdditions,
                                                  startLoading:
                                                      state.startLoading,
                                                ),
                                                builder:
                                                    (
                                                      context,
                                                      ({
                                                        List<String>
                                                        selectedAdditions,
                                                        bool startLoading,
                                                      })
                                                      additionsModel,
                                                    ) {
                                                      final bool isSelected =
                                                          additionsModel
                                                              .selectedAdditions
                                                              .contains(key);
                                                      return GestureDetector(
                                                        onTap:
                                                            additionsModel
                                                                .startLoading
                                                            ? null
                                                            : () =>
                                                                  SelectProductCubit.get(
                                                                    context,
                                                                  ).selectAndUnselectAddition(
                                                                    key,
                                                                    price,
                                                                  ),
                                                        child: AnimatedContainer(
                                                          duration: Duration(
                                                            milliseconds: 250,
                                                          ),
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                horizontal:
                                                                    16.r,
                                                                vertical: 10.r,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: isSelected
                                                                ? ColorManager.appMainColor(
                                                                    context:
                                                                        bottomSheetBuilderContext,
                                                                  )
                                                                : ColorManager.appMainColorReverse(
                                                                    context:
                                                                        bottomSheetBuilderContext,
                                                                  ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  30.r,
                                                                ),
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: Colors
                                                                    .black
                                                                    .withValues(
                                                                      alpha:
                                                                          0.05,
                                                                    ),
                                                                blurRadius: 6.r,
                                                                offset: Offset(
                                                                  0,
                                                                  3.r,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Text(
                                                                key,
                                                                style:
                                                                    TextStyles.font16Regular(
                                                                      context:
                                                                          context,
                                                                    ).copyWith(
                                                                      color:
                                                                          isSelected
                                                                          ? ColorManager.themeSameColor(
                                                                              context: bottomSheetBuilderContext,
                                                                            )
                                                                          : ColorManager.themeReverseColor(
                                                                              context: bottomSheetBuilderContext,
                                                                            ),
                                                                      fontWeight:
                                                                          isSelected
                                                                          ? FontWeight.bold
                                                                          : FontWeight.normal,
                                                                    ),
                                                              ),
                                                              SizedBox(
                                                                height: 4.r,
                                                              ),
                                                              Text(
                                                                "EGP",
                                                                style:
                                                                    TextStyles.font14Regular(
                                                                      context:
                                                                          context,
                                                                    ).copyWith(
                                                                      color:
                                                                          isSelected
                                                                          ? ColorManager.themeSameColor(
                                                                              context: bottomSheetBuilderContext,
                                                                            )
                                                                          : ColorManager.themeReverseColor(
                                                                              context: bottomSheetBuilderContext,
                                                                            ),
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      );
                                                    },
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (product
                                      .productEntity
                                      .productAdditions
                                      .isNotEmpty)
                                    SizedBox(height: 8.r),
                                  Text(
                                    "Counter :",
                                    style: TextStyles.font18SemiBold(
                                      context: bottomSheetBuilderContext,
                                    ),
                                  ),
                                  SizedBox(height: 8.r),
                                  BlocSelector<
                                    SelectProductCubit,
                                    SelectProductStates,
                                    ({int counter, bool startLoading})
                                  >(
                                    selector: (state) => (
                                      counter: state.counter,
                                      startLoading: state.startLoading,
                                    ),
                                    builder:
                                        (
                                          context,
                                          ({int counter, bool startLoading})
                                          counterModel,
                                        ) {
                                          bool canDecrease =
                                              counterModel.counter > 1 &&
                                              !counterModel.startLoading;
                                          bool canIncrease =
                                              (product
                                                          .productEntity
                                                          .productMaxPieces ==
                                                      null ||
                                                  counterModel.counter <
                                                      product
                                                          .productEntity
                                                          .productMaxPieces!) &&
                                              !counterModel.startLoading;

                                          return Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10.r,
                                              vertical: 8.r,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ColorManager.appMainColor(
                                                context:
                                                    bottomSheetBuilderContext,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(30.r),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.05),
                                                  blurRadius: 6.r,
                                                  offset: Offset(0, 3.r),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                GestureDetector(
                                                  onTap: canDecrease
                                                      ? () =>
                                                            SelectProductCubit.get(
                                                              context,
                                                            ).decreaseCounter(
                                                              product,
                                                            )
                                                      : null,
                                                  child: AnimatedContainer(
                                                    duration: Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    width: 36.r,
                                                    height: 36.r,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: canDecrease
                                                          ? ColorManager.appMainColorReverse(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.grey(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                    ),
                                                    child: Icon(
                                                      Icons.remove,
                                                      color: canDecrease
                                                          ? ColorManager.themeSameColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.themeReverseColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                      size: 22.r,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 10.r),
                                                Text(
                                                  '${counterModel.counter}',
                                                  style: TextStyles.font22SemiBold(
                                                    context:
                                                        bottomSheetBuilderContext,
                                                  ),
                                                ),
                                                SizedBox(width: 10.r),
                                                GestureDetector(
                                                  onTap: canIncrease
                                                      ? () =>
                                                            SelectProductCubit.get(
                                                              context,
                                                            ).increaseCounter(
                                                              product,
                                                            )
                                                      : null,
                                                  child: AnimatedContainer(
                                                    duration: Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    width: 36.r,
                                                    height: 36.r,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: canIncrease
                                                          ? ColorManager.appMainColorReverse(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.grey(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                    ),
                                                    child: Icon(
                                                      Icons.add,
                                                      color: canIncrease
                                                          ? ColorManager.themeSameColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.themeReverseColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                      size: 22.r,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                  ),
                                  SizedBox(height: 8.r),
                                  BlocSelector<
                                    SelectProductCubit,
                                    SelectProductStates,
                                    double
                                  >(
                                    selector: (state) => state.productPrice,
                                    builder: (context, productPrice) {
                                      return Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Total Price:",
                                            style: TextStyles.font18SemiBold(
                                              context:
                                                  bottomSheetBuilderContext,
                                            ),
                                          ),
                                          SizedBox(width: 6.r),
                                          Text(
                                            "${productPrice.toStringAsFixed(1)} EGP",
                                            style: TextStyles.font20SemiBold(
                                              context:
                                                  bottomSheetBuilderContext,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  SizedBox(height: 8.r),
                                  Text(
                                    "Notes : ",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyles.font18SemiBold(
                                      context: bottomSheetBuilderContext,
                                    ),
                                  ),
                                  SizedBox(height: 5.r),
                                  BlocSelector<
                                    SelectProductCubit,
                                    SelectProductStates,
                                    bool
                                  >(
                                    selector: (SelectProductStates state) =>
                                        state.startLoading,
                                    builder:
                                        (
                                          BuildContext notesBuilderContext,
                                          bool startLoading,
                                        ) {
                                          return NotesOrDescriptionTextField(
                                            controller: SelectProductCubit.get(
                                              notesBuilderContext,
                                            ).notesController,
                                            enable: !startLoading,
                                            label: "",
                                          );
                                        },
                                  ),
                                  SizedBox(height: 8.r),
                                  BlocSelector<
                                    SelectProductCubit,
                                    SelectProductStates,
                                    ({
                                      bool isReviewsLoading,
                                      bool isReviewsOpened,
                                      List<ReviewsEntity>? reviews,
                                      bool startLoading,
                                    })
                                  >(
                                    selector: (SelectProductStates state) => (
                                      isReviewsOpened: state.isReviewsOpened,
                                      isReviewsLoading: state.isReviewsLoading,
                                      reviews: state.reviews,
                                      startLoading: state.startLoading,
                                    ),
                                    builder:
                                        (
                                          BuildContext reviewsBuilderContext,
                                          ({
                                            bool isReviewsLoading,
                                            bool isReviewsOpened,
                                            List<ReviewsEntity>? reviews,
                                            bool startLoading,
                                          })
                                          reviewsModel,
                                        ) {
                                          return Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  GestureDetector(
                                                    onTap:
                                                        reviewsModel
                                                                .isReviewsLoading ||
                                                            reviewsModel
                                                                .startLoading
                                                        ? null
                                                        : () async {
                                                            if (reviewsModel
                                                                .isReviewsOpened) {
                                                              SelectProductCubit.get(
                                                                reviewsBuilderContext,
                                                              ).closeReviews();
                                                            } else {
                                                              if (reviewsModel
                                                                      .reviews ==
                                                                  null) {
                                                                SelectProductCubit.get(
                                                                  reviewsBuilderContext,
                                                                ).getReviews(
                                                                  product,
                                                                );
                                                              } else {
                                                                SelectProductCubit.get(
                                                                  reviewsBuilderContext,
                                                                ).openReviews();
                                                              }
                                                            }
                                                          },
                                                    child: Row(
                                                      children: [
                                                        Text(
                                                          "Reviews",
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyles.font26Bold(
                                                            context:
                                                                bottomSheetBuilderContext,
                                                          ),
                                                        ),
                                                        SizedBox(width: 8),
                                                        AnimatedRotation(
                                                          turns:
                                                              reviewsModel
                                                                  .isReviewsOpened
                                                              ? 0.5
                                                              : 0,
                                                          duration:
                                                              const Duration(
                                                                milliseconds:
                                                                    200,
                                                              ),
                                                          child: Icon(
                                                            Icons
                                                                .keyboard_arrow_down_outlined,
                                                            color: ColorManager.themeReverseColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                            size: 24.r,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      ...List.generate(
                                                        product
                                                            .productEntity
                                                            .productFullStars
                                                            .toInt(),
                                                        (_) => Icon(
                                                          Icons.star,
                                                          color: ColorManager.appMainColorReverse(
                                                            context:
                                                                bottomSheetBuilderContext,
                                                          ),
                                                          size: 20.r,
                                                        ),
                                                      ),
                                                      ...List.generate(
                                                        product
                                                            .productEntity
                                                            .productHalfStars
                                                            .toInt(),
                                                        (_) => Icon(
                                                          Icons.star_half,
                                                          color: ColorManager.appMainColorReverse(
                                                            context:
                                                                bottomSheetBuilderContext,
                                                          ),
                                                          size: 20.r,
                                                        ),
                                                      ),
                                                      ...List.generate(
                                                        product
                                                            .productEntity
                                                            .productEmptyStars
                                                            .toInt(),
                                                        (_) => Icon(
                                                          Icons.star_border,
                                                          color: ColorManager.appMainColorReverse(
                                                            context:
                                                                bottomSheetBuilderContext,
                                                          ),
                                                          size: 20.r,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 6.r),
                                              if (reviewsModel.isReviewsLoading)
                                                LinearProgressIndicator(),
                                              if (reviewsModel.isReviewsLoading)
                                                SizedBox(height: 6.r),
                                              ConditionalBuilder(
                                                condition: reviewsModel
                                                    .isReviewsOpened,
                                                builder: (_) => ConditionalBuilder(
                                                  condition: reviewsModel
                                                      .isReviewsLoading,
                                                  builder: (_) =>
                                                      const SizedBox.shrink(),
                                                  fallback: (_) => ConditionalBuilder(
                                                    condition: reviewsModel
                                                        .reviews!
                                                        .isNotEmpty,
                                                    builder: (_) => ListView.separated(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemBuilder: (_, index) => Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Container(
                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    15.r,
                                                                  ),
                                                              color: ColorManager.appMainColor(
                                                                context:
                                                                    bottomSheetBuilderContext,
                                                              ),
                                                            ),
                                                            clipBehavior: Clip
                                                                .antiAliasWithSaveLayer,
                                                            padding:
                                                                EdgeInsetsDirectional.all(
                                                                  8.r,
                                                                ),
                                                            child: Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Column(
                                                                  children: [
                                                                    SizedBox(
                                                                      height:
                                                                          2.r,
                                                                    ),
                                                                    Container(
                                                                      width:
                                                                          35.r,
                                                                      height:
                                                                          35.r,
                                                                      decoration: BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      clipBehavior:
                                                                          Clip.antiAliasWithSaveLayer,
                                                                      child: CachedNetworkImage(
                                                                        imageUrl:
                                                                            "${reviewsModel.reviews![index].reviewerImage}",
                                                                        fit: BoxFit
                                                                            .cover,
                                                                        placeholder:
                                                                            (
                                                                              context,
                                                                              url,
                                                                            ) => Center(
                                                                              child: Platform.isIOS
                                                                                  ? CupertinoActivityIndicator()
                                                                                  : CircularProgressIndicator(),
                                                                            ),
                                                                        errorWidget:
                                                                            (
                                                                              context,
                                                                              url,
                                                                              error,
                                                                            ) => Center(
                                                                              child: Icon(
                                                                                Icons.broken_image,
                                                                                size: 25.r,
                                                                                color: ColorManager.grey(
                                                                                  context: bottomSheetBuilderContext,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                SizedBox(
                                                                  width: 10.w,
                                                                ),
                                                                Expanded(
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        containsArabic(
                                                                          reviewsModel
                                                                              .reviews![index]
                                                                              .reviewText,
                                                                        )
                                                                        ? CrossAxisAlignment
                                                                              .end
                                                                        : CrossAxisAlignment
                                                                              .start,
                                                                    children: [
                                                                      Row(
                                                                        children: [
                                                                          Expanded(
                                                                            child: Text(
                                                                              reviewsModel.reviews![index].reviewerName,
                                                                              maxLines: 1,
                                                                              overflow: TextOverflow.ellipsis,
                                                                              style: TextStyles.font20Regular(
                                                                                context: bottomSheetBuilderContext,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            5.r,
                                                                      ),
                                                                      Text(
                                                                        reviewsModel
                                                                            .reviews![index]
                                                                            .reviewText,
                                                                        textDirection:
                                                                            containsArabic(
                                                                              reviewsModel.reviews![index].reviewText,
                                                                            )
                                                                            ? TextDirection.rtl
                                                                            : TextDirection.ltr,
                                                                        style:
                                                                            TextStyles.font21Regular(
                                                                              context: bottomSheetBuilderContext,
                                                                            ).copyWith(
                                                                              height: 1,
                                                                            ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional.only(
                                                                  start: 8.w,
                                                                  top: 1.r,
                                                                ),
                                                            child: Text(
                                                              '${reviewsModel.reviews![index].reviewDate}',
                                                              style:
                                                                  TextStyles.font14Regular(
                                                                    context:
                                                                        bottomSheetBuilderContext,
                                                                  ).copyWith(
                                                                    color: ColorManager.grey(
                                                                      context:
                                                                          bottomSheetBuilderContext,
                                                                    ),
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      separatorBuilder:
                                                          (_, __) => SizedBox(
                                                            height: 10.r,
                                                          ),
                                                      itemCount: reviewsModel
                                                          .reviews!
                                                          .length,
                                                    ),
                                                    fallback: (_) => Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          "no reviews yet",
                                                          style:
                                                              TextStyles.font20Regular(
                                                                context:
                                                                    bottomSheetBuilderContext,
                                                              ).copyWith(
                                                                color: ColorManager.grey(
                                                                  context:
                                                                      bottomSheetBuilderContext,
                                                                ),
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                fallback: (_) =>
                                                    const SizedBox.shrink(),
                                              ),
                                            ],
                                          );
                                        },
                                  ),
                                  SizedBox(height: 6.r),
                                  BlocSelector<
                                    SelectProductCubit,
                                    SelectProductStates,
                                    ({
                                      int selectedSpecifiesLength,
                                      bool startLoading,
                                    })
                                  >(
                                    selector: (SelectProductStates state) => (
                                      selectedSpecifiesLength:
                                          state.selectedSpecifies.length,
                                      startLoading: state.startLoading,
                                    ),
                                    builder:
                                        (
                                          BuildContext addButtonBuilderContext,
                                          ({
                                            int selectedSpecifiesLength,
                                            bool startLoading,
                                          })
                                          addButton,
                                        ) {
                                          return ConditionalBuilder(
                                            condition: !addButton.startLoading,
                                            builder: (_) => SharedButton(
                                              text: "Add To Cart",
                                              func:
                                                  addButton
                                                          .selectedSpecifiesLength !=
                                                      product
                                                          .productEntity
                                                          .productSpecifies
                                                          .length
                                                  ? null
                                                  : AppConstants.user == null
                                                  ? () {
                                                      bottomSheetBuilderContext
                                                          .trackedPush(
                                                            Routes
                                                                .registerScreen,
                                                            extra: true,
                                                          );
                                                    }
                                                  : () => SelectProductCubit.get(
                                                      addButtonBuilderContext,
                                                    ).addButton(product),
                                            ),
                                            fallback: (_) => Column(
                                              children: [
                                                SizedBox(
                                                  width: double.infinity,
                                                ),
                                                Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ],
                                            ),
                                          );
                                        },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0.r),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(bottomSheetBuilderContext);
                              },
                              child: Container(
                                height: 30.r,
                                width: 30.r,
                                decoration: BoxDecoration(
                                  color: ColorManager.themeReverseColor(
                                    context: bottomSheetBuilderContext,
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4.r,
                                      offset: Offset(0, 2.r),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.arrow_back,
                                  color: ColorManager.themeSameColor(
                                    context: bottomSheetBuilderContext,
                                  ),
                                  size: 20.r,
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                          Padding(
                            padding: EdgeInsets.all(8.0.r),
                            child: BlocSelector<AppCubit, AppStates, bool>(
                              selector: (AppStates state) => state.likes.any((
                                item,
                              ) {
                                if (item is ProductAddressHeadersEntity) {
                                  return item.productId ==
                                      product.productEntity.productId;
                                } else if (item is OfferAddressHeadersEntity) {
                                  return item.offerId ==
                                      product.productEntity.productId;
                                } else {
                                  return false;
                                }
                              }),
                              builder: (_, isLiked) {
                                return GestureDetector(
                                  onTap: () {
                                    if (AppConstants.user == null) {
                                      bottomSheetBuilderContext.trackedPush(
                                        Routes.registerScreen,
                                        extra: true,
                                      );
                                      return;
                                    }
                                    if (isLiked) {
                                      AppConstants.appCubit.unlike(
                                        item: product,
                                      );
                                    } else {
                                      AppConstants.appCubit.like(item: product);
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(4.r),
                                    decoration: BoxDecoration(
                                      color: isLiked
                                          ? Colors.red
                                          : Colors.black45,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_outline,
                                      color: Colors.white,
                                      size: 20.r,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {});
  }
}
