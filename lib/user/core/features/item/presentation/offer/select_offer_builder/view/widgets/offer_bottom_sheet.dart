import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/review/reviews_entity.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/constants/offer_bottom_sheet_variables.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_back_and_like_row.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_counter_builder.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_description.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_images.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_name.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_products.dart';

import 'package:shopping/user/injection_container.dart' as di;
import '../../../../../../../router/routes.dart';
import '../../../../../../../utils/color_manager.dart';
import '../../../../../../../utils/text_styles.dart';
import '../../../../../../../utils/app_constants.dart';
import '../../../../../../../components/shared_button.dart';
import '../../../../../../../text_form_fields/notes_or_description_text_field.dart';
import '../../../../../../../utils/contains_arabic.dart';
import '../../controller/select_offer_cubit.dart';
import '../../controller/select_offer_states.dart';

WidgetBuilder offerBottomSheet({
  required BuildContext pageContext,
  required OfferWithRealProductsValues offer,
}) {
  return (BuildContext bottomSheetBuilderContext) {
    final double theOldPrice = OfferBottomSheetVariables.getOfferOldPrice(
      offer: offer,
    );
    final double bottomPaddingForKeyboard =
        OfferBottomSheetVariables.getBottomPadding(bottomSheetBuilderContext);

    return BlocProvider(
      create: (_) => di.sl<SelectOfferCubit>()..start(offer: offer),
      child: BlocListener<SelectOfferCubit, SelectOfferStates>(
        listener: (listenerContext, listenerState) =>
            OfferBottomSheetVariables.listener(
              listenerContext,
              listenerState,
              pageContext,
              bottomSheetBuilderContext,
            ),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPaddingForKeyboard),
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
                        const OfferImagesBuilder(),
                        Padding(
                          padding: EdgeInsets.all(10.0.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              OfferName(offerName: offer.offerName),
                              SizedBox(height: 8.h),
                              OfferDescription(offerDescription: offer.offerDescription),
                              OfferProducts(offer: offer),
                              SizedBox(height: 8.r),
                              OfferCounterBuilder(offer: offer),
                              SizedBox(height: 8.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 8.h,
                                  horizontal: 12.w,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorManager.appMainColor(
                                    context: bottomSheetBuilderContext,
                                  ),
                                  borderRadius: BorderRadius.circular(12.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        BlocSelector<
                                          SelectOfferCubit,
                                          SelectOfferStates,
                                          num
                                        >(
                                          selector: (state) => state.oldPrice,
                                          builder: (BuildContext con, oldPrice) => Text(
                                            "${oldPrice.toStringAsFixed(1)} EGP",
                                            style:
                                                TextStyles.font14SemiBold(
                                                  context:
                                                      bottomSheetBuilderContext,
                                                ).copyWith(
                                                  color: ColorManager.grey(
                                                    context:
                                                        bottomSheetBuilderContext,
                                                  ),
                                                  decoration: TextDecoration
                                                      .lineThrough,
                                                  decorationColor: Colors.red,
                                                  decorationThickness: 2,
                                                ),
                                          ),
                                        ),
                                        BlocSelector<
                                          SelectOfferCubit,
                                          SelectOfferStates,
                                          num
                                        >(
                                          selector: (state) => state.newPrice,
                                          builder:
                                              (
                                                BuildContext con,
                                                newPrice,
                                              ) => Text(
                                                "${newPrice.toStringAsFixed(1)} EGP",
                                                style: Theme.of(con)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                      fontSize: 20.r,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 4.h,
                                        horizontal: 8.w,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent,
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: Text(
                                        "-${((theOldPrice - offer.offerNewPrice) / theOldPrice * 100).toStringAsFixed(1)}%",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.r,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 8.h,
                                  horizontal: 12.w,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorManager.appMainColor(
                                    context: bottomSheetBuilderContext,
                                  ),
                                  borderRadius: BorderRadius.circular(12.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ConditionalBuilder(
                                  condition:
                                      AppConstants.offerDateInlineCondition(
                                            theOffer: offer,
                                          ) ==
                                          AppConstants.expiredText ||
                                      AppConstants.offerDateInlineCondition(
                                            theOffer: offer,
                                          ) ==
                                          AppConstants.untilStocksLastText,
                                  builder: (BuildContext context) => Text(
                                    AppConstants.offerDateInlineCondition(
                                      theOffer: offer,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        TextStyles.font21Bold(
                                          context: bottomSheetBuilderContext,
                                        ).copyWith(
                                          color:
                                              AppConstants.offerDateInlineCondition(
                                                    theOffer: offer,
                                                  ) ==
                                                  AppConstants.expiredText
                                              ? ColorManager.grey(
                                                  context:
                                                      bottomSheetBuilderContext,
                                                )
                                              : ColorManager.themeReverseColor(
                                                  context:
                                                      bottomSheetBuilderContext,
                                                ),
                                        ),
                                  ),
                                  fallback: (_) => StreamBuilder<int>(
                                    stream: Stream.periodic(
                                      const Duration(seconds: 1),
                                      (_) => 0,
                                    ),
                                    builder: (context, snapshot) {
                                      final remainingText =
                                          AppConstants.offerDateInlineCondition(
                                            theOffer: offer,
                                          );

                                      if (remainingText ==
                                          AppConstants.expiredText) {
                                        Navigator.pop(
                                          bottomSheetBuilderContext,
                                        );
                                        return const SizedBox.shrink();
                                      }

                                      String formattedTime = remainingText;

                                      try {
                                        if (remainingText.contains(":")) {
                                          final parts = remainingText
                                              .split(":")
                                              .map(int.parse)
                                              .toList();
                                          final hours = parts[0];
                                          final minutes = parts[1];
                                          final seconds = parts[2];

                                          List<String> humanReadable = [];
                                          if (hours > 0) {
                                            humanReadable.add("${hours}h");
                                          }
                                          if (minutes > 0) {
                                            humanReadable.add("${minutes}m");
                                          }
                                          humanReadable.add("${seconds}s");

                                          formattedTime = humanReadable.join(
                                            " ",
                                          );
                                        }
                                      } catch (_) {}

                                      return Text(
                                        formattedTime,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            TextStyles.font21Bold(
                                              context:
                                                  bottomSheetBuilderContext,
                                            ).copyWith(
                                              color:
                                                  ColorManager.themeReverseColor(
                                                    context:
                                                        bottomSheetBuilderContext,
                                                  ),
                                            ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                "Notes : ",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(bottomSheetBuilderContext)
                                    .textTheme
                                    .bodyMedium!
                                    .copyWith(fontSize: 19.r),
                              ),
                              SizedBox(height: 5.h),
                              BlocSelector<
                                SelectOfferCubit,
                                SelectOfferStates,
                                bool
                              >(
                                selector: (SelectOfferStates state) =>
                                    state.startLoading,
                                builder:
                                    (
                                      BuildContext notesBuilderContext,
                                      bool startLoading,
                                    ) {
                                      return NotesOrDescriptionTextField(
                                        controller: SelectOfferCubit.get(
                                          notesBuilderContext,
                                        ).notesController,
                                        enable: !startLoading,
                                        label: "",
                                      );
                                    },
                              ),
                              SizedBox(height: 8.h),
                              BlocSelector<
                                SelectOfferCubit,
                                SelectOfferStates,
                                ({
                                  bool isReviewsLoading,
                                  bool isReviewsOpened,
                                  List<ReviewsEntity>? reviews,
                                  bool startLoading,
                                })
                              >(
                                selector: (SelectOfferStates state) => (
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
                                                MainAxisAlignment.spaceBetween,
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
                                                          SelectOfferCubit.get(
                                                            reviewsBuilderContext,
                                                          ).closeReviews();
                                                        } else {
                                                          if (reviewsModel
                                                                  .reviews ==
                                                              null) {
                                                            SelectOfferCubit.get(
                                                              reviewsBuilderContext,
                                                            ).getReviews(offer);
                                                          } else {
                                                            SelectOfferCubit.get(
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
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          Theme.of(
                                                                reviewsBuilderContext,
                                                              )
                                                              .textTheme
                                                              .bodyMedium!
                                                              .copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 26.r,
                                                              ),
                                                    ),
                                                    SizedBox(width: 8),
                                                    AnimatedRotation(
                                                      turns:
                                                          reviewsModel
                                                              .isReviewsOpened
                                                          ? 0.5
                                                          : 0,
                                                      duration: const Duration(
                                                        milliseconds: 200,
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
                                                    offer.offerFullStars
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
                                                    offer.offerHalfStars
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
                                                    offer.offerEmptyStars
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
                                          SizedBox(height: 6.h),
                                          if (reviewsModel.isReviewsLoading)
                                            LinearProgressIndicator(),
                                          if (reviewsModel.isReviewsLoading)
                                            SizedBox(height: 6.h),
                                          ConditionalBuilder(
                                            condition:
                                                reviewsModel.isReviewsOpened,
                                            builder: (_) => ConditionalBuilder(
                                              condition:
                                                  reviewsModel.isReviewsLoading,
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
                                                                  height: 2.h,
                                                                ),
                                                                Container(
                                                                  width: 35.r,
                                                                  height: 35.r,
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
                                                                          child:
                                                                              Platform.isIOS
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
                                                                            size:
                                                                                25.r,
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
                                                                          reviewsModel
                                                                              .reviews![index]
                                                                              .reviewerName,
                                                                          maxLines:
                                                                              1,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          style: TextStyles.font20Regular(
                                                                            context:
                                                                                bottomSheetBuilderContext,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  SizedBox(
                                                                    height: 5.h,
                                                                  ),
                                                                  Text(
                                                                    reviewsModel
                                                                        .reviews![index]
                                                                        .reviewText,
                                                                    textDirection:
                                                                        containsArabic(
                                                                          reviewsModel
                                                                              .reviews![index]
                                                                              .reviewText,
                                                                        )
                                                                        ? TextDirection
                                                                              .rtl
                                                                        : TextDirection
                                                                              .ltr,
                                                                    style: TextStyles.font21Regular(
                                                                      context:
                                                                          bottomSheetBuilderContext,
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
                                                              top: 1.h,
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
                                                  separatorBuilder: (_, __) =>
                                                      SizedBox(height: 10.h),
                                                  itemCount: reviewsModel
                                                      .reviews!
                                                      .length,
                                                ),
                                                fallback: (_) => Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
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
                              SizedBox(height: 6.h),
                              BlocSelector<
                                SelectOfferCubit,
                                SelectOfferStates,
                                ({int checkedProductsLength, bool startLoading})
                              >(
                                selector: (SelectOfferStates state) => (
                                  checkedProductsLength:
                                      state.checkedProducts.length,
                                  startLoading: state.startLoading,
                                ),
                                builder:
                                    (
                                      BuildContext notesBuilderContext,
                                      ({
                                        int checkedProductsLength,
                                        bool startLoading,
                                      })
                                      addOfferButtonModel,
                                    ) {
                                      return ConditionalBuilder(
                                        condition:
                                            !addOfferButtonModel.startLoading,
                                        builder: (_) => SharedButton(
                                          text: "Add To Cart",
                                          func:
                                              addOfferButtonModel
                                                      .checkedProductsLength <
                                                  offer.offerProducts.length
                                              ? null
                                              : AppConstants.user == null
                                              ? () {
                                                  bottomSheetBuilderContext
                                                      .trackedPush(
                                                        Routes.registerScreen,
                                                        extra: true,
                                                      );
                                                }
                                              : () {
                                                  SelectOfferCubit.get(
                                                    notesBuilderContext,
                                                  ).addButton(offer);
                                                },
                                        ),
                                        fallback: (context) => Column(
                                          children: [
                                            SizedBox(width: double.infinity),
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
                  OfferBackAndLikeRow(
                    offer: offer,
                    bottomSheetBuilderContext: bottomSheetBuilderContext,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  };
}
