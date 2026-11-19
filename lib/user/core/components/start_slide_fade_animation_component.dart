import 'package:cupertino_ui/cupertino_ui.dart';

import 'custom_slide_fade_in_animation.dart';

class StartSlideFadeAnimationComponent extends StatelessWidget {
  final int widgetIndexInAllAnimatedComponents;
  final bool slideVertically;
  final bool startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically;
  final bool performTheAnimation;
  final void Function(bool)? isLastComponent;
  final Widget child;
  const StartSlideFadeAnimationComponent({super.key,
    required this.widgetIndexInAllAnimatedComponents,
    required this.slideVertically,
    required this.startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
    required this.performTheAnimation,
    this.isLastComponent,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomSlideFadeInAnimation(
      animationDelay: Duration(milliseconds: (widgetIndexInAllAnimatedComponents - 1) * 50),
      slideAxis: slideVertically ? SlideAxis.y : SlideAxis.x,
      slideFromOffset: startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically ? 0.1 : -0.1,
      animate: performTheAnimation,
      onComplete: isLastComponent == null ? null : (_) {
        isLastComponent?.call(false);
      },
      child: child,
    );
  }
}
