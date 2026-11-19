import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

enum SlideAxis { x, y }

class CustomSlideFadeInAnimation extends StatelessWidget {
  final Widget child;
  final Duration animationDelay;
  final Duration animationDuration;
  final SlideAxis slideAxis;
  final double slideFromOffset;
  final bool animate;
  final Function(AnimationController controller)? onComplete;


  const CustomSlideFadeInAnimation({
    super.key,
    required this.child,
    required this.animationDelay,
    this.animationDuration = const Duration(milliseconds: 800),
    required this.slideAxis,
    required this.slideFromOffset,
    required this.animate,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    if(!animate)
    {
      return child;
    }
    else
    {
      final animation = child
          .animate(onComplete: onComplete,delay: animationDelay)
          .fadeIn(duration: animationDuration,delay: animationDelay);

      if (slideAxis == SlideAxis.x) {
        return animation.slideX(begin: slideFromOffset, end: 0, duration: animationDuration,);
      } else {
        return animation.slideY(begin: slideFromOffset, end: 0, duration: animationDuration,);
      }
    }
  }
}