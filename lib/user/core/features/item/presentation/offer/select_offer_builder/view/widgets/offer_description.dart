import 'package:flutter/material.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/contains_arabic.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class OfferDescription extends StatelessWidget {
  final String? offerDescription;
  const OfferDescription({super.key, required this.offerDescription});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            offerDescription ?? "No Description",
            maxLines: 200,
            overflow: TextOverflow.ellipsis,
            textDirection: containsArabic(offerDescription ?? "No Description")
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: TextStyles.font19Regular(
              context: context,
            ).copyWith(color: ColorManager.grey(context: context)),
          ),
        ),
      ],
    );
  }
}
