import 'dart:ui';

import '../../route_paths.dart';
import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton {
  static const Set<String> authScreensWhichCanMoveFromItToRegisterScreen = {
    RoutePaths.onBoardingScreen,
    RoutePaths.startupScreen,
    RoutePaths.authenticationScreen,
    RoutePaths.verificationScreen,
    RoutePaths.profileSetupScreen,
    RoutePaths.profileMapScreen,
    RoutePaths.checkPhoneScreen,
  };

  const HandleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton();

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
    final bool isAuthenticationScreenPartOfTransition =
        goingTo == RoutePaths.authenticationScreen ||
        comingFrom == RoutePaths.authenticationScreen;
    final bool
    isHandlingAuthenticationTransition = LiveAnimationNavigationFlagsManager
        .isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
        .value;

    return !isGoingToGuestMode &&
        !isComingFromAnAuthenticationScreen &&
        !isGoingToAnAuthenticationScreen &&
        isAuthenticationScreenPartOfTransition &&
        !isHandlingAuthenticationTransition;
  }
}
