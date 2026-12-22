import 'package:flutter/animation.dart';

class RouteAnimationFlagsManager {
  static bool isNavigatingAfterSuccessfulAuthentication = false;
  static bool isNavigatingToAppAsGuest = false;
  static bool isOpeningRegisterInGuestMode = false;

  static Animation<double>? transitionAnimationWithFlagResetListener;
  static void Function(AnimationStatus)? transitionFlagResetListener;

  static bool get hasActiveTransitionFlags =>
      isNavigatingAfterSuccessfulAuthentication ||
      isNavigatingToAppAsGuest ||
      isOpeningRegisterInGuestMode;

  static void resetTransitionFlagsWhenAnimationEnds(
    Animation<double> animation,
  ) {
    if (!hasActiveTransitionFlags ||
        transitionAnimationWithFlagResetListener != null) {
      return;
    }

    void resetTransitionFlagsAfterAnimationEnds(AnimationStatus status) {
      if (!identical(transitionAnimationWithFlagResetListener, animation)) {
        return;
      }

      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        resetTransitionFlags();
        animation.removeStatusListener(resetTransitionFlagsAfterAnimationEnds);
        transitionAnimationWithFlagResetListener = null;
        transitionFlagResetListener = null;
      }
    }

    transitionAnimationWithFlagResetListener = animation;
    transitionFlagResetListener = resetTransitionFlagsAfterAnimationEnds;
    animation.addStatusListener(resetTransitionFlagsAfterAnimationEnds);
  }

  static void detachTransitionFlagResetListener() {
    final Animation<double>? animation =
        transitionAnimationWithFlagResetListener;
    final void Function(AnimationStatus)? listener =
        transitionFlagResetListener;

    if (animation != null && listener != null) {
      animation.removeStatusListener(listener);
    }

    transitionAnimationWithFlagResetListener = null;
    transitionFlagResetListener = null;
  }

  static void resetTransitionFlags() {
    isNavigatingAfterSuccessfulAuthentication = false;
    isNavigatingToAppAsGuest = false;
    isOpeningRegisterInGuestMode = false;
  }
}
