import 'package:flutter/animation.dart';

class RouteAnimationFlagsManager {
  // will write it in global logout method
  static bool isLogOut = false;
  static bool isOpeningRegisterInGuestMode = false;
  static bool isCancelingSlideUpRegisterScreenSuggestion = false;

  static Animation<double>? transitionAnimationWithFlagResetListener;
  static void Function(AnimationStatus)? transitionFlagResetListener;

  static bool get hasActiveTransitionFlags => isLogOut || isOpeningRegisterInGuestMode || isCancelingSlideUpRegisterScreenSuggestion;

  static void resetTransitionFlagsWhenAnimationEnds(Animation<double> animation) {
    if (!hasActiveTransitionFlags) {
      return;
    }

    if (identical(transitionAnimationWithFlagResetListener, animation)) {
      return;
    }

    final Animation<double>? previousAnimation = transitionAnimationWithFlagResetListener;
    final void Function(AnimationStatus)? previousListener = transitionFlagResetListener;
    if (previousAnimation != null && previousListener != null) {
      previousAnimation.removeStatusListener(previousListener);
      print('[RouteAnimationFlagsManager] Replaced a listener attached to a different animation.');
    }

    void resetTransitionFlagsAfterAnimationEnds(AnimationStatus status) {
      if (!identical(transitionAnimationWithFlagResetListener, animation)) {
        return;
      }

      if (status == AnimationStatus.forward || status == AnimationStatus.reverse) {
        print('[RouteAnimation] Started: status=$status, value=${animation.value}.');
        return;
      }

      if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
        print('[RouteAnimation] Finished: status=$status, value=${animation.value}.');
        resetTransitionFlags();
        print('[RouteAnimationFlagsManager] Reset all transition flags: isLogOut=$isLogOut, isOpeningRegisterInGuestMode=$isOpeningRegisterInGuestMode, isCancelingSlideUpRegisterScreenSuggestion=$isCancelingSlideUpRegisterScreenSuggestion.');
        animation.removeStatusListener(resetTransitionFlagsAfterAnimationEnds);
        transitionAnimationWithFlagResetListener = null;
        transitionFlagResetListener = null;
      }
    }

    transitionAnimationWithFlagResetListener = animation;
    transitionFlagResetListener = resetTransitionFlagsAfterAnimationEnds;
    animation.addStatusListener(resetTransitionFlagsAfterAnimationEnds);
    if (animation.status == AnimationStatus.forward || animation.status == AnimationStatus.reverse) {
      print('[RouteAnimation] Started: status=${animation.status}, value=${animation.value}.');
    } else {
      print('[RouteAnimationFlagsManager] Attached reset listener; waiting for animation to start. Current status=${animation.status}.');
    }
  }

  static void resetTransitionFlags() {
    isLogOut = false;
    isOpeningRegisterInGuestMode = false;
    isCancelingSlideUpRegisterScreenSuggestion = false;
  }
}
