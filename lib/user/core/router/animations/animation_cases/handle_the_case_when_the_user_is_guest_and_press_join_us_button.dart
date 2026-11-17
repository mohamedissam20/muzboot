import 'dart:ui';

import '../../routes.dart';
import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton {
  static const Set<String> authScreensWhichCanMoveFromItToRegisterScreen = {
    Routes.onBoardingScreen,
    Routes.splashScreen,
    Routes.checkMailScreen,
    Routes.checkPhoneScreen,
    Routes.createAccountScreen,
    Routes.forgetPasswordScreen,
    Routes.resetPasswordScreen,
    Routes.rememberMeScreen,
  };

  HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton({
    required String? comingFrom,
    required String? goingTo,
    required void Function(Offset?) slideOutEndOffset,
  }) {
    if (freezeRegisterBackgroundScreenWhileJoinUs(
      comingFrom: comingFrom,
      goingTo: goingTo,
    )) {
      slideOutEndOffset(Offset.zero);
    }
  }

  bool freezeRegisterBackgroundScreenWhileJoinUs({
    required String? comingFrom,
    required String? goingTo,
  }) {
    final bool isGoingToGuestMode = LiveAnimationNavigationFlagsManager
        .isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations
        .value;
    final bool isComingFromAnAuthenticationScreen =
        authScreensWhichCanMoveFromItToRegisterScreen.contains(comingFrom);
    final bool isGoingToAnAuthenticationScreen =
        authScreensWhichCanMoveFromItToRegisterScreen.contains(goingTo);
    final bool isRegisterScreenPartOfTransition =
        goingTo == Routes.registerScreen || comingFrom == Routes.registerScreen;
    final bool isHandlingRegisterAuthenticationTransition =
        LiveAnimationNavigationFlagsManager
            .isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
            .value;

    return !isGoingToGuestMode &&
        !isComingFromAnAuthenticationScreen &&
        !isGoingToAnAuthenticationScreen &&
        isRegisterScreenPartOfTransition &&
        !isHandlingRegisterAuthenticationTransition;
  }
}
