import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/review/reviews_entity.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/contains_arabic.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class OfferReviews extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const OfferReviews({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap:
                          reviewsModel.isReviewsLoading ||
                              reviewsModel.startLoading
                          ? null
                          : () async {
                              if (reviewsModel.isReviewsOpened) {
                                SelectOfferCubit.get(
                                  reviewsBuilderContext,
                                ).closeReviews();
                              } else {
                                if (reviewsModel.reviews == null) {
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
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(reviewsBuilderContext)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 26.r,
                                ),
                          ),
                          SizedBox(width: 8),
                          AnimatedRotation(
                            turns: reviewsModel.isReviewsOpened ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.keyboard_arrow_down_outlined,
                              color: ColorManager.themeReverseColor(
                                context: context,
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
                          offer.offerFullStars.toInt(),
                          (_) => Icon(
                            Icons.star,
                            color: ColorManager.appMainColorReverse(
                              context: context,
                            ),
                            size: 20.r,
                          ),
                        ),
                        ...List.generate(
                          offer.offerHalfStars.toInt(),
                          (_) => Icon(
                            Icons.star_half,
                            color: ColorManager.appMainColorReverse(
                              context: context,
                            ),
                            size: 20.r,
                          ),
                        ),
                        ...List.generate(
                          offer.offerEmptyStars.toInt(),
                          (_) => Icon(
                            Icons.star_border,
                            color: ColorManager.appMainColorReverse(
                              context: context,
                            ),
                            size: 20.r,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                if (reviewsModel.isReviewsLoading) LinearProgressIndicator(),
                if (reviewsModel.isReviewsLoading) SizedBox(height: 6.h),
                ConditionalBuilder(
                  condition: reviewsModel.isReviewsOpened,
                  builder: (_) => ConditionalBuilder(
                    condition: reviewsModel.isReviewsLoading,
                    builder: (_) => const SizedBox.shrink(),
                    fallback: (_) => ConditionalBuilder(
                      condition: reviewsModel.reviews!.isNotEmpty,
                      builder: (_) => ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (_, index) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15.r),
                                color: ColorManager.appMainColor(
                                  context: context,
                                ),
                              ),
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              padding: EdgeInsetsDirectional.all(8.r),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    children: [
                                      SizedBox(height: 2.h),
                                      Container(
                                        width: 35.r,
                                        height: 35.r,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                        ),
                                        clipBehavior:
                                            Clip.antiAliasWithSaveLayer,
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              "${reviewsModel.reviews![index].reviewerImage}",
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
                                                        context,
                                                  ),
                                                ),
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          containsArabic(
                                            reviewsModel
                                                .reviews![index]
                                                .reviewText,
                                          )
                                          ? CrossAxisAlignment.end
                                          : CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                reviewsModel
                                                    .reviews![index]
                                                    .reviewerName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyles.font20Regular(
                                                  context:
                                                      context,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 5.h),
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
                                              ? TextDirection.rtl
                                              : TextDirection.ltr,
                                          style: TextStyles.font21Regular(
                                            context: context,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: 8.w,
                                top: 1.h,
                              ),
                              child: Text(
                                '${reviewsModel.reviews![index].reviewDate}',
                                style:
                                    TextStyles.font14Regular(
                                      context: context,
                                    ).copyWith(
                                      color: ColorManager.grey(
                                        context: context,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                        separatorBuilder: (_, __) => SizedBox(height: 10.h),
                        itemCount: reviewsModel.reviews!.length,
                      ),
                      fallback: (_) => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "no reviews yet",
                            style:
                                TextStyles.font20Regular(
                                  context: context,
                                ).copyWith(
                                  color: ColorManager.grey(
                                    context: context,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  fallback: (_) => const SizedBox.shrink(),
                ),
              ],
            );
          },
    );
  }
}
