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

  static bool _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;

  static bool isRouteSessionResetTransitionActive = false;

  static bool _shouldResetLiveAnimationNavigationFlags() {
    return isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
            .value ||
        isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations
            .value ||
        isTapingOnJoinUsToStartRegisterSlideUpAnimation.value;
  }

  static void _resetLiveAnimationNavigationFlags() {
    isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
        .resetFlag();
    isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations
        .resetFlag();
    isTapingOnJoinUsToStartRegisterSlideUpAnimation.resetFlag();
  }

  static void resetAfterRouteSessionTransitionDisposal() {
    _resetLiveAnimationNavigationFlags();
    _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;
    isRouteSessionResetTransitionActive = false;
  }

  static void resetLiveAnimationNavigationFlagsAfterAnimation(
    Animation<double> animation,
  ) {
    if (isRouteSessionResetTransitionActive) return;

    final bool isAnyOfLiveAnimationNavigationFlagsTrueAndNeedToBeReset =
        _shouldResetLiveAnimationNavigationFlags();

    if (!isAnyOfLiveAnimationNavigationFlagsTrueAndNeedToBeReset ||
        _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded) {
      return;
    }

    _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = true;

    void listener(AnimationStatus status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        _resetLiveAnimationNavigationFlags();
        _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;
        animation.removeStatusListener(listener);
      }
    }

    animation.addStatusListener(listener);
  }
}
