import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import '../../validators/contains_arabic.dart';

enum TextPositionIfNotSliding { center, notCenter }

class IfTextBigThenSlide extends StatelessWidget {
  final String text;
  final TextStyle textStyle;
  final TextPositionIfNotSliding ifTextIsNotBig;

  const IfTextBigThenSlide({
    super.key,
    required this.text,
    required this.textStyle,
    required this.ifTextIsNotBig,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        // نقيس عرض النص فعليا
        final textSpan = TextSpan(text: text, style: textStyle);
        final textPainter = TextPainter(
          text: textSpan,
          maxLines: 1,
          textDirection:
          containsArabic(text) ? TextDirection.rtl : TextDirection.ltr,
        )..layout(maxWidth: double.infinity);

        final bool isOverflowing = textPainter.width > constraints.maxWidth;
        final double height = textPainter.computeLineMetrics().isNotEmpty
            ? textPainter.computeLineMetrics().first.height
            : textPainter.height;

        if (isOverflowing) {
          return SizedBox(
            height: height,
            width: constraints.maxWidth,
            child: ClipRect(
              child: Marquee(
                text: text,
                style: textSpan.style,
                scrollAxis: Axis.horizontal,
                blankSpace: 20.0,
                velocity: text.length > 50 ? 60 : 40,
                pauseAfterRound: const Duration(seconds: 3),
                textScaleFactor: 1.0,
                textDirection: containsArabic(textSpan.text!) ? TextDirection.rtl : TextDirection.ltr,
              ),
            ),
          );
        }

        return Align(
          alignment: ifTextIsNotBig == TextPositionIfNotSliding.center
              ? Alignment.center
              : containsArabic(text)
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
            textDirection:
            containsArabic(text) ? TextDirection.rtl : TextDirection.ltr,
          ),
        );
      },
    );
  }
}
