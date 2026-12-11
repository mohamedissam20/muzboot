import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:marquee/marquee.dart';

enum TextPositionIfNotSliding { center, notCenter }

class IfTextBigThenSlide extends StatelessWidget {
  final String text;
  final TextStyle? textStyle;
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
      builder: (BuildContext context, BoxConstraints constraints) {
        final TextStyle resolvedTextStyle =
            textStyle ??
            Theme.of(context).textTheme.bodyMedium ??
            const TextStyle();
        final TextDirection textDirection = Directionality.of(context);
        final TextScaler textScaler = MediaQuery.textScalerOf(context);
        final TextSpan textSpan = TextSpan(
          text: text,
          style: resolvedTextStyle,
        );
        final TextPainter textPainter = TextPainter(
          text: textSpan,
          maxLines: 1,
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout();

        final bool isOverflowing =
            constraints.maxWidth.isFinite &&
            textPainter.width > constraints.maxWidth;
        final double height = textPainter.height;
        final double fontSize = math
            .max(1.0, resolvedTextStyle.fontSize ?? 14)
            .toDouble();
        final double textScaleFactor = textScaler.scale(fontSize) / fontSize;
        final Alignment textAlignment =
            ifTextIsNotBig == TextPositionIfNotSliding.center
            ? Alignment.center
            : textDirection == TextDirection.rtl
            ? Alignment.centerRight
            : Alignment.centerLeft;

        if (isOverflowing) {
          if (MediaQuery.disableAnimationsOf(context)) {
            return Align(
              alignment: textAlignment,
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: resolvedTextStyle,
                textDirection: textDirection,
              ),
            );
          }

          return SizedBox(
            height: height + 1,
            width: constraints.maxWidth,
            child: Semantics(
              label: text,
              child: ExcludeSemantics(
                child: Marquee(
                  text: text,
                  style: resolvedTextStyle,
                  scrollAxis: Axis.horizontal,
                  blankSpace: 20.0,
                  velocity: text.length > 50 ? 60 : 40,
                  pauseAfterRound: const Duration(seconds: 3),
                  textScaleFactor: textScaleFactor,
                  textDirection: textDirection,
                ),
              ),
            ),
          );
        }

        return Align(
          alignment: textAlignment,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: resolvedTextStyle,
            textDirection: textDirection,
          ),
        );
      },
    );
  }
}
