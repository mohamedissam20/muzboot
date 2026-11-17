import 'package:flutter/animation.dart';

class LiveAnimationNavigationFlags {
  bool _flag = false;

  bool get value => _flag;

  set value(bool newValue) {
    _flag = newValue;
  }

  void prepareForStartingAnimation() {
    _flag = true;
  }

  void resetFlag() {
    _flag = false;
  }
}

class LiveAnimationNavigationFlagsManager {
  static final LiveAnimationNavigationFlags isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation = LiveAnimationNavigationFlags();
  static final LiveAnimationNavigationFlags isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations = LiveAnimationNavigationFlags();
  static final LiveAnimationNavigationFlags isTapingOnJoinUsToStartRegisterSlideUpAnimation = LiveAnimationNavigationFlags();

  static bool _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;

  static bool _shouldResetLiveAnimationNavigationFlags() =>
      isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.value == true ||
      isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.value == true ||
      isTapingOnJoinUsToStartRegisterSlideUpAnimation.value == true;

  static void _resetLiveAnimationNavigationFlags() {
    isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.resetFlag();
    isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.resetFlag();
    isTapingOnJoinUsToStartRegisterSlideUpAnimation.resetFlag();
  }

  static void resetLiveAnimationNavigationFlagsAfterAnimation(Animation<double> animation) {
    final bool isAnyOfLiveAnimationNavigationFlagsTrueAndNeedToBeReset = _shouldResetLiveAnimationNavigationFlags();

    if (!isAnyOfLiveAnimationNavigationFlagsTrueAndNeedToBeReset || _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded) {
      return;
    }

    _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = true;

    void listener(AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _resetLiveAnimationNavigationFlags();
        _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;
        animation.removeStatusListener(listener);
      }
    }

    animation.addStatusListener(listener);
  }
}
