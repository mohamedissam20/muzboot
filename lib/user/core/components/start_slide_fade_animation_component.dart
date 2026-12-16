import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'custom_slide_fade_in_animation.dart';

class StartSlideFadeAnimationComponent extends StatefulWidget {
  final int widgetIndexInAllAnimatedComponents;
  final bool slideVertically;
  final bool
  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically;
  final bool performTheAnimation;
  final VoidCallback? onAnimationCompleted;
  final VoidCallback? onLastComponentBuilt;
  final Widget child;
  const StartSlideFadeAnimationComponent({
    super.key,
    required this.widgetIndexInAllAnimatedComponents,
    required this.slideVertically,
    required this.startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
    required this.performTheAnimation,
    this.onAnimationCompleted,
    this.onLastComponentBuilt,
    required this.child,
  });

  @override
  State<StartSlideFadeAnimationComponent> createState() =>
      StartSlideFadeAnimationComponentState();
}

class StartSlideFadeAnimationComponentState
    extends State<StartSlideFadeAnimationComponent> {
  @override
  void initState() {
    super.initState();
    final VoidCallback? onLastComponentBuilt = widget.onLastComponentBuilt;
    if (!widget.performTheAnimation || onLastComponentBuilt == null) return;

    WidgetsBinding.instance.addPostFrameCallback((Duration frameDuration) {
      if (!mounted || !widget.performTheAnimation) return;
      widget.onLastComponentBuilt?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int delayMilliseconds = math
        .max(0, (widget.widgetIndexInAllAnimatedComponents - 1) * 50)
        .toInt();
    final double slideFromOffset = widget.slideVertically
        ? widget.startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically
              ? 0.1
              : -0.1
        : widget
              .startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically
        ? -0.1
        : 0.1;

    return CustomSlideFadeInAnimation(
      animationDelay: Duration(milliseconds: delayMilliseconds),
      slideAxis: widget.slideVertically ? SlideAxis.y : SlideAxis.x,
      slideFromOffset: slideFromOffset,
      animate: widget.performTheAnimation,
      onComplete: widget.onAnimationCompleted == null
          ? null
          : (AnimationController animationController) =>
                widget.onAnimationCompleted?.call(),
      child: widget.child,
    );
  }
}
