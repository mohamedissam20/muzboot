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
  static final LiveAnimationNavigationFlags isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation = LiveAnimationNavigationFlags();
  static final LiveAnimationNavigationFlags isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations = LiveAnimationNavigationFlags();
  static final LiveAnimationNavigationFlags isTapingOnJoinUsToStartRegisterSlideUpAnimation = LiveAnimationNavigationFlags();

  static bool _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;
  static Animation<double>? animationWaitingForNavigationFlagsReset;
  static void Function(AnimationStatus)? navigationFlagsResetListener;

  static bool _shouldResetLiveAnimationNavigationFlags() {
    return isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.value || isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.value || isTapingOnJoinUsToStartRegisterSlideUpAnimation.value;
  }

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
      if (!identical(animationWaitingForNavigationFlagsReset, animation)) {
        return;
      }

      if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
        _resetLiveAnimationNavigationFlags();
        _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;
        animation.removeStatusListener(listener);
        animationWaitingForNavigationFlagsReset = null;
        navigationFlagsResetListener = null;
      }
    }

    animationWaitingForNavigationFlagsReset = animation;
    navigationFlagsResetListener = listener;
    animation.addStatusListener(listener);
  }

  static void prepareForRouteSessionReset() {
    final Animation<double>? animation =
        animationWaitingForNavigationFlagsReset;
    final void Function(AnimationStatus)? listener = navigationFlagsResetListener;

    if (animation != null && listener != null) {
      animation.removeStatusListener(listener);
    }

    animationWaitingForNavigationFlagsReset = null;
    navigationFlagsResetListener = null;
    _ifTrueThenAnimationStartsAndIfFalseThenAnimationEnded = false;
  }
}
