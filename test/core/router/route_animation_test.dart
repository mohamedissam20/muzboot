import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/router/animations/live_animation_navigation_flags.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';

void main() {
  group('CircularRevealClipper', () {
    test('covers the full viewport at the end of the transition', () {
      final CircularRevealClipper clipper = CircularRevealClipper(
        revealPercent: 1,
      );
      final Rect bounds = clipper.getClip(const Size(200, 100)).getBounds();

      expect(bounds.width, closeTo(sqrt(200 * 200 + 100 * 100), 0.001));
      expect(bounds.left, lessThan(0));
      expect(bounds.top, lessThan(0));
      expect(bounds.right, greaterThan(200));
      expect(bounds.bottom, greaterThan(100));
      expect(
        clipper.shouldReclip(CircularRevealClipper(revealPercent: 1)),
        isFalse,
      );
      expect(
        clipper.shouldReclip(CircularRevealClipper(revealPercent: 0.5)),
        isTrue,
      );
    });

    test('clamps progress outside the animation range', () {
      final Rect zeroBounds = CircularRevealClipper(revealPercent: -1)
          .getClip(const Size(200, 100))
          .getBounds();
      final Rect fullBounds = CircularRevealClipper(revealPercent: 8)
          .getClip(const Size(200, 100))
          .getBounds();

      expect(zeroBounds.width, 0);
      expect(fullBounds.width, closeTo(sqrt(200 * 200 + 100 * 100), 0.001));
    });
  });

  group('LiveAnimationNavigationFlagsManager', () {
    test('resets transition flags when the animation completes', () {
      final LiveAnimationNavigationFlags flag =
          LiveAnimationNavigationFlagsManager
              .isTapingOnJoinUsToStartRegisterSlideUpAnimation;
      final AnimationController animation = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 300),
      );
      flag.prepareForStartingAnimation();
      LiveAnimationNavigationFlagsManager.resetLiveAnimationNavigationFlagsAfterAnimation(
        animation,
      );

      animation.value = 1;

      expect(flag.value, isFalse);
      animation.dispose();
    });

    test('resets transition flags if navigation reverses and is dismissed', () {
      final LiveAnimationNavigationFlags
      flag = LiveAnimationNavigationFlagsManager
          .isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations;
      final AnimationController animation = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 300),
      );
      flag.prepareForStartingAnimation();
      LiveAnimationNavigationFlagsManager.resetLiveAnimationNavigationFlagsAfterAnimation(
        animation,
      );

      animation.value = 0.5;
      animation.value = 0;

      expect(flag.value, isFalse);
      animation.dispose();
    });
  });

  test(
    'route transitions use a short duration suitable for page navigation',
    () {
      expect(
        RouteAnimationManager.transitionDuration,
        const Duration(milliseconds: 400),
      );
    },
  );
}
