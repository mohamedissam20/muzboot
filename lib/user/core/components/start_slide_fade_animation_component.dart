import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'custom_slide_fade_in_animation.dart';

class StartSlideFadeAnimationComponent extends StatelessWidget {
  final int widgetIndexInAllAnimatedComponents;
  final bool slideVertically;
  final bool
  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically;
  final bool performTheAnimation;
  final VoidCallback? onAnimationCompleted;
  final Widget child;
  const StartSlideFadeAnimationComponent({
    super.key,
    required this.widgetIndexInAllAnimatedComponents,
    required this.slideVertically,
    required this.startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
    required this.performTheAnimation,
    this.onAnimationCompleted,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final int delayMilliseconds = math
        .max(0, (widgetIndexInAllAnimatedComponents - 1) * 50)
        .toInt();
    final double slideFromOffset = slideVertically
        ? startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically
              ? 0.1
              : -0.1
        : startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically
        ? -0.1
        : 0.1;

    return CustomSlideFadeInAnimation(
      animationDelay: Duration(milliseconds: delayMilliseconds),
      slideAxis: slideVertically ? SlideAxis.y : SlideAxis.x,
      slideFromOffset: slideFromOffset,
      animate: performTheAnimation,
      onComplete: onAnimationCompleted == null
          ? null
          : (AnimationController animationController) =>
                onAnimationCompleted?.call(),
      child: child,
    );
  }
}
