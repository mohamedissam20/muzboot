import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/review/reviews_entity.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/contains_arabic.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ItemReviewsBuilder extends StatelessWidget {
  final bool isReviewsOpened;
  final bool isReviewsLoading;
  final bool startLoading;
  final List<ReviewsEntity>? reviews;
  final num fullStars;
  final num halfStars;
  final num emptyStars;
  final VoidCallback onToggleReviews;

  const ItemReviewsBuilder({
    super.key,
    required this.isReviewsOpened,
    required this.isReviewsLoading,
    required this.startLoading,
    required this.reviews,
    required this.fullStars,
    required this.halfStars,
    required this.emptyStars,
    required this.onToggleReviews,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: isReviewsLoading || startLoading ? null : onToggleReviews,
              child: Row(
                children: [
                  Text(
                    "Reviews",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.font26Bold(context: context),
                  ),
                  SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isReviewsOpened ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_outlined,
                      color: ColorManager.themeReverseColor(context: context),
                      size: 24.r,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                ...List.generate(
                  fullStars.toInt(),
                  (_) => Icon(
                    Icons.star,
                    color: ColorManager.appMainColorReverse(context: context),
                    size: 20.r,
                  ),
                ),
                ...List.generate(
                  halfStars.toInt(),
                  (_) => Icon(
                    Icons.star_half,
                    color: ColorManager.appMainColorReverse(context: context),
                    size: 20.r,
                  ),
                ),
                ...List.generate(
                  emptyStars.toInt(),
                  (_) => Icon(
                    Icons.star_border,
                    color: ColorManager.appMainColorReverse(context: context),
                    size: 20.r,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 6.r),
        if (isReviewsLoading) LinearProgressIndicator(),
        if (isReviewsLoading) SizedBox(height: 6.r),
        ConditionalBuilder(
          condition: isReviewsOpened,
          builder: (_) => ConditionalBuilder(
            condition: isReviewsLoading,
            builder: (_) => const SizedBox.shrink(),
            fallback: (_) => ConditionalBuilder(
              condition: reviews!.isNotEmpty,
              builder: (_) => ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews!.length,
                separatorBuilder: (_, __) => SizedBox(height: 10.r),
                itemBuilder: (_, index) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15.r),
                        color: ColorManager.appMainColor(context: context),
                      ),
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      padding: EdgeInsetsDirectional.all(8.r),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              SizedBox(height: 2.r),
                              Container(
                                width: 35.r,
                                height: 35.r,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: CachedNetworkImage(
                                  imageUrl:
                                      "${reviews![index].reviewerImage}",
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Center(
                                    child: Platform.isIOS
                                        ? const CupertinoActivityIndicator()
                                        : const CircularProgressIndicator(),
                                  ),
                                  errorWidget: (context, url, error) => Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 25.r,
                                      color:
                                          ColorManager.grey(context: context),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: containsArabic(
                                reviews![index].reviewText,
                              )
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        reviews![index].reviewerName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyles.font20Regular(
                                          context: context,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5.r),
                                Text(
                                  reviews![index].reviewText,
                                  textDirection: containsArabic(
                                    reviews![index].reviewText,
                                  )
                                      ? TextDirection.rtl
                                      : TextDirection.ltr,
                                  style: TextStyles.font21Regular(
                                    context: context,
                                  ).copyWith(height: 1),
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
                        top: 1.r,
                      ),
                      child: Text(
                        '${reviews![index].reviewDate}',
                        style: TextStyles.font14Regular(
                          context: context,
                        ).copyWith(
                          color: ColorManager.grey(context: context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              fallback: (_) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "no reviews yet",
                    style: TextStyles.font20Regular(
                      context: context,
                    ).copyWith(
                      color: ColorManager.grey(context: context),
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
  }
}
