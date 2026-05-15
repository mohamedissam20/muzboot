import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class OfferExpirationDate extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const OfferExpirationDate({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: ColorManager.appMainColorReverse(context: context),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ConditionalBuilder(
        condition:
            AppConstants.offerDateInlineCondition(theOffer: offer) ==
                AppConstants.expiredText ||
            AppConstants.offerDateInlineCondition(theOffer: offer) ==
                AppConstants.untilStocksLastText,
        builder: (BuildContext context) => Text(
          AppConstants.offerDateInlineCondition(theOffer: offer),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font21Bold(context: context)
              .copyWith(
                color:
                    AppConstants.offerDateInlineCondition(theOffer: offer) ==
                        AppConstants.expiredText
                    ? ColorManager.grey(context: context)
                    : ColorManager.themeReverseColor(
                        context: context,
                      ),
              ),
        ),
        fallback: (_) => StreamBuilder<int>(
          stream: Stream.periodic(const Duration(seconds: 1), (_) => 0),
          builder: (context, snapshot) {
            final remainingText = AppConstants.offerDateInlineCondition(
              theOffer: offer,
            );

            if (remainingText == AppConstants.expiredText) {
              Navigator.pop(context);
              return const SizedBox.shrink();
            }

            String formattedTime = remainingText;

            try {
              if (remainingText.contains(":")) {
                final parts = remainingText.split(":").map(int.parse).toList();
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

                formattedTime = humanReadable.join(" ");
              }
            } catch (_) {}

            return Text(
              formattedTime,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.font21Bold(context: context)
                  .copyWith(
                    color: ColorManager.themeReverseColor(
                      context: context,
                    ),
                  ),
            );
          },
        ),
      ),
    );
  }
}
