import 'dart:ui';

import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenCancelSlideUpJoinUsOffer {
  const HandleTheCaseWhenCancelSlideUpJoinUsOffer();

  void apply({required String? goingTo,required String? comingFrom,required void Function(Offset) slideOutEndOffset,required Set<String> authScreensWhichCanMoveFromItToRegisterScreen}) {
    if (!LiveAnimationNavigationFlagsManager.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.value && !LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.value && !authScreensWhichCanMoveFromItToRegisterScreen.contains(goingTo)) {
      print("object");
    }
  }
}
