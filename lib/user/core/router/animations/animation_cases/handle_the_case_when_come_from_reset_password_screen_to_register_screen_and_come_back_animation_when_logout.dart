import 'dart:ui';

import '../../route_paths.dart';
import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout {
  const HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout();

  void apply({
    required String? goingTo,
    required String? comingFrom,
    required void Function(Offset) slideInBeginOffset,
    required void Function(Offset) slideOutEndOffset,
  }) {
    final bool isReturningFromPasswordRecovery =
        LiveAnimationNavigationFlagsManager
            .isReturningFromPasswordRecovery
            .value &&
        comingFrom == RoutePaths.verificationScreen &&
        goingTo == RoutePaths.authenticationScreen;
    final bool isLoggingOutToAuthentication =
        LiveAnimationNavigationFlagsManager
            .isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
            .value &&
        goingTo == RoutePaths.authenticationScreen &&
        comingFrom != RoutePaths.verificationScreen;

    if (isReturningFromPasswordRecovery || isLoggingOutToAuthentication) {
      slideInBeginOffset(const Offset(-1, 0));
      slideOutEndOffset(const Offset(1, 0));
    }
  }
}
