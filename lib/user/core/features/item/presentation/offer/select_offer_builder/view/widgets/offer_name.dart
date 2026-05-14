import 'package:flutter/material.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class OfferName extends StatelessWidget {
  final String offerName;
  const OfferName({super.key, required this.offerName});

  @override
  Widget build(BuildContext context) {
    return IfTextBigThenSlide(
      text: offerName,
      textStyle: TextStyles.font25Bold(context: context),
      ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
    );
  }
}
