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
  static final LiveAnimationNavigationFlags isReturningFromPasswordRecovery =
      LiveAnimationNavigationFlags();

  static bool isWaitingForNavigationAnimation = false;

  static bool shouldResetLiveAnimationNavigationFlags() {
    return isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
            .value ||
        isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations
            .value ||
        isTapingOnJoinUsToStartRegisterSlideUpAnimation.value ||
        isReturningFromPasswordRecovery.value;
  }

  static void resetLiveAnimationNavigationFlags() {
    isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
        .resetFlag();
    isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations
        .resetFlag();
    isTapingOnJoinUsToStartRegisterSlideUpAnimation.resetFlag();
    isReturningFromPasswordRecovery.resetFlag();
  }

  static void resetLiveAnimationNavigationFlagsAfterAnimation(
    Animation<double> animation,
  ) {
    if (!shouldResetLiveAnimationNavigationFlags() ||
        isWaitingForNavigationAnimation) {
      return;
    }

    isWaitingForNavigationAnimation = true;

    void resetWhenAnimationCompletes(AnimationStatus status) {
      if (status != AnimationStatus.completed &&
          status != AnimationStatus.dismissed) {
        return;
      }
      resetLiveAnimationNavigationFlags();
      isWaitingForNavigationAnimation = false;
      animation.removeStatusListener(resetWhenAnimationCompletes);
    }

    animation.addStatusListener(resetWhenAnimationCompletes);
  }
}
