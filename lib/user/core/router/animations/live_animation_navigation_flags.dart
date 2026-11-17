import 'package:flutter/animation.dart';

class LiveAnimationNavigationFlags {
  bool value = false;

  void prepareForStartingAnimation() {
    value = true;
  }

  void resetFlag() {
    value = false;
  }
}

class LiveAnimationNavigationFlagsManager {
  static final LiveAnimationNavigationFlags
  isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation =
      LiveAnimationNavigationFlags();
  static final LiveAnimationNavigationFlags
  isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations =
      LiveAnimationNavigationFlags();
  static final LiveAnimationNavigationFlags
  isTapingOnJoinUsToStartRegisterSlideUpAnimation =
      LiveAnimationNavigationFlags();

  static Animation<double>? animationWithResetListener;
  static AnimationStatusListener? animationStatusListener;

  static bool shouldResetLiveAnimationNavigationFlags() {
    return isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
            .value ||
        isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations
            .value ||
        isTapingOnJoinUsToStartRegisterSlideUpAnimation.value;
  }

  static void resetLiveAnimationNavigationFlags() {
    isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
        .resetFlag();
    isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations
        .resetFlag();
    isTapingOnJoinUsToStartRegisterSlideUpAnimation.resetFlag();
  }

  static void resetLiveAnimationNavigationFlagsAfterAnimation(
    Animation<double> animation,
  ) {
    if (!shouldResetLiveAnimationNavigationFlags() ||
        animation.status == AnimationStatus.completed ||
        identical(animationWithResetListener, animation)) {
      return;
    }

    final Animation<double>? previousAnimation = animationWithResetListener;
    final AnimationStatusListener? previousListener = animationStatusListener;
    if (previousAnimation != null && previousListener != null) {
      previousAnimation.removeStatusListener(previousListener);
    }

    void listener(AnimationStatus status) {
      final bool hasAnimationEnded =
          status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed;
      if (!hasAnimationEnded) {
        return;
      }

      animation.removeStatusListener(listener);
      if (identical(animationWithResetListener, animation)) {
        animationWithResetListener = null;
        animationStatusListener = null;
        resetLiveAnimationNavigationFlags();
      }
    }

    animationWithResetListener = animation;
    animationStatusListener = listener;
    animation.addStatusListener(listener);
  }
}
