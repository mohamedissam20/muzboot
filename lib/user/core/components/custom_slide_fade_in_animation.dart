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
  final void Function(AnimationController controller)? onComplete;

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
    if (!animate) return child;

    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final Duration effectiveDuration = disableAnimations
        ? Duration.zero
        : animationDuration;
    final Duration effectiveDelay = disableAnimations
        ? Duration.zero
        : animationDelay;

    final Animate animation = child
        .animate(onComplete: onComplete, delay: effectiveDelay)
        .fadeIn(duration: effectiveDuration);

    if (slideAxis == SlideAxis.x) {
      return animation.slideX(
        begin: slideFromOffset,
        end: 0,
        duration: effectiveDuration,
      );
    }

    return animation.slideY(
      begin: slideFromOffset,
      end: 0,
      duration: effectiveDuration,
    );
  }
}
