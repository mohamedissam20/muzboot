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
    final bool isReturningFromResetPasswordToRegister =
        comingFrom == RoutePaths.resetPasswordScreen &&
        goingTo == RoutePaths.registerScreen;
    final bool isLoggingInOrLoggingOutWithRegisterTransition =
        LiveAnimationNavigationFlagsManager
            .isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
            .value &&
        ((goingTo == RoutePaths.registerScreen &&
                comingFrom != RoutePaths.rememberMeScreen) ||
            goingTo == RoutePaths.rememberMeScreen);

    if (isReturningFromResetPasswordToRegister ||
        isLoggingInOrLoggingOutWithRegisterTransition) {
      slideInBeginOffset(const Offset(-1, 0));
      slideOutEndOffset(const Offset(1, 0));
    }
  }
}
