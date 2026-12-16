import 'package:flutter/animation.dart';

class RouteAnimationFlagsManager {
  static bool isLoginOrLogoutTransition = false;
  static bool isGuestTransition = false;
  static bool isOpeningRegisterFromOnboarding = false;

  static Animation<double>? animationWaitingForFlagsReset;
  static void Function(AnimationStatus)? flagsResetListener;

  static bool get hasActiveFlags =>
      isLoginOrLogoutTransition ||
      isGuestTransition ||
      isOpeningRegisterFromOnboarding;

  static void resetFlagsAfterAnimation(Animation<double> animation) {
    if (!hasActiveFlags || animationWaitingForFlagsReset != null) return;

    void resetFlagsWhenAnimationEnds(AnimationStatus status) {
      if (!identical(animationWaitingForFlagsReset, animation)) return;

      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        resetFlags();
        animation.removeStatusListener(resetFlagsWhenAnimationEnds);
        animationWaitingForFlagsReset = null;
        flagsResetListener = null;
      }
    }

    animationWaitingForFlagsReset = animation;
    flagsResetListener = resetFlagsWhenAnimationEnds;
    animation.addStatusListener(resetFlagsWhenAnimationEnds);
  }

  static void prepareForRouteSessionReset() {
    final Animation<double>? animation = animationWaitingForFlagsReset;
    final void Function(AnimationStatus)? listener = flagsResetListener;

    if (animation != null && listener != null) {
      animation.removeStatusListener(listener);
    }

    animationWaitingForFlagsReset = null;
    flagsResetListener = null;
  }

  static void resetFlags() {
    isLoginOrLogoutTransition = false;
    isGuestTransition = false;
    isOpeningRegisterFromOnboarding = false;
  }
}
