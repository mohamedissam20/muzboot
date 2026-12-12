import 'dart:ui';

import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenCancelSlideUpJoinUsOffer {
  const HandleTheCaseWhenCancelSlideUpJoinUsOffer();

  void apply({required String? goingTo,required String? comingFrom, required void Function(Offset) slideOutEndOffset, required void Function(Offset) slideInBeginOffset, required Set<String> authScreens}) {
    if (!LiveAnimationNavigationFlagsManager.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.value && !LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.value && !authScreens.contains(goingTo)) {
      slideOutEndOffset(Offset.zero);
      slideInBeginOffset(const Offset(0, 1));
    }
  }
}
