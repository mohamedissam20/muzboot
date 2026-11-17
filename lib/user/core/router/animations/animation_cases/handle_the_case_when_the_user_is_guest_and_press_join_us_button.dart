import 'dart:ui';

import 'package:shopping/user/core/router/routes.dart';

import 'all_animation_cases.dart';
import 'live_animation_navigation_flags.dart';

class HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton extends AllAnimationCases {
  HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton({required super.goingTo, required super.comingFrom, required super.slideInBeginOffset, required super.slideOutEndOffset}) {
    final bool freezeRegisterBackgroundScreenWhileJoinUss = freezeRegisterBackgroundScreenWhileJoinUs(comingFrom: comingFrom, goingTo: goingTo);

    if (freezeRegisterBackgroundScreenWhileJoinUss) {
      slideOutEndOffset(Offset.zero);
    }
  }

  final Set<String> _authScreensWhichCanMoveFromItToRegisterScreen = {Routes.onBoardingScreen, Routes.splashScreen, Routes.checkMailScreen, Routes.checkPhoneScreen, Routes.createAccountScreen, Routes.forgetPasswordScreen, Routes.resetPasswordScreen, Routes.rememberMeScreen};

  bool freezeRegisterBackgroundScreenWhileJoinUs({required String? comingFrom, required String? goingTo}) {
    final bool ifComingFromOrGoingToAuthScreens = _authScreensWhichCanMoveFromItToRegisterScreen.contains(comingFrom) || _authScreensWhichCanMoveFromItToRegisterScreen.contains(goingTo);
    return LiveAnimationNavigationFlagsManager.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.value == false &&
        !ifComingFromOrGoingToAuthScreens &&
        (goingTo == Routes.registerScreen || comingFrom == Routes.registerScreen) &&
        LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.value == false;
  }
}
