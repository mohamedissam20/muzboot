import 'dart:ui';

import '../../route_paths.dart';
import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton {
  static const Set<String> authScreensWhichCanMoveFromItToRegisterScreen = {
    RoutePaths.onBoardingScreen,
    RoutePaths.splashScreen,
    RoutePaths.checkMailScreen,
    RoutePaths.checkPhoneScreen,
    RoutePaths.createAccountScreen,
    RoutePaths.forgetPasswordScreen,
    RoutePaths.resetPasswordScreen,
    RoutePaths.rememberMeScreen,
  };

  const HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton();

  void apply({
    required String? comingFrom,
    required String? goingTo,
    required void Function(Offset) slideOutEndOffset,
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
        goingTo == RoutePaths.registerScreen ||
        comingFrom == RoutePaths.registerScreen;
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
