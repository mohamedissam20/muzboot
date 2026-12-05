import 'dart:ui';

import '../../route_paths.dart';
import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton {

  const HandleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton();

  void apply({required String? comingFrom, required String? goingTo, required void Function(Offset) slideOutEndOffset, required Set<String> authScreensWhichCanMoveFromItToRegisterScreen}) {
    if (freezeRegisterBackgroundScreenWhileJoinUs(comingFrom: comingFrom, goingTo: goingTo,authScreensWhichCanMoveFromItToRegisterScreen : authScreensWhichCanMoveFromItToRegisterScreen)) {
      slideOutEndOffset(Offset.zero);
    }
  }

  bool freezeRegisterBackgroundScreenWhileJoinUs({required String? comingFrom, required String? goingTo, required Set<String> authScreensWhichCanMoveFromItToRegisterScreen}) {
    final bool isGoingToGuestMode = LiveAnimationNavigationFlagsManager.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.value;
    final bool isComingFromAnAuthenticationScreen = authScreensWhichCanMoveFromItToRegisterScreen.contains(comingFrom);
    final bool isGoingToAnAuthenticationScreen = authScreensWhichCanMoveFromItToRegisterScreen.contains(goingTo);
    final bool isRegisterScreenPartOfTransition = goingTo == RoutePaths.registerScreen || comingFrom == RoutePaths.registerScreen;
    final bool isHandlingRegisterAuthenticationTransition = LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.value;

    return !isGoingToGuestMode && !isComingFromAnAuthenticationScreen && !isGoingToAnAuthenticationScreen && isRegisterScreenPartOfTransition && !isHandlingRegisterAuthenticationTransition;
  }
}
