import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'custom_slide_fade_in_animation.dart';

class StartSlideFadeAnimationComponent extends StatefulWidget {
  final int widgetIndexInAllAnimatedComponents;
  final bool slideVertically;
  final bool
  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically;
  final Widget child;
  const StartSlideFadeAnimationComponent({
    super.key,
    required this.widgetIndexInAllAnimatedComponents,
    required this.slideVertically,
    required this.startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
    required this.child,
  });

  @override
  State<StartSlideFadeAnimationComponent> createState() =>
      StartSlideFadeAnimationComponentState();
}

class StartSlideFadeAnimationComponentState
    extends State<StartSlideFadeAnimationComponent> {
  bool animationHasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!animationHasStarted && TickerMode.valuesOf(context).enabled) {
      animationHasStarted = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!animationHasStarted) return widget.child;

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
      child: widget.child,
    );
  }
}
