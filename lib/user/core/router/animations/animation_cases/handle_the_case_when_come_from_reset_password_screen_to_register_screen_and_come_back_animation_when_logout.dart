import 'dart:ui';

import '../../routes.dart';
import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout {
  HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout({
    required String? goingTo,
    required String? comingFrom,
    required void Function(Offset?) slideInBeginOffset,
    required void Function(Offset?) slideOutEndOffset,
  }) {
    final bool isReturningFromResetPasswordToRegister =
        comingFrom == Routes.resetPasswordScreen &&
        goingTo == Routes.registerScreen;
    final bool isLoggingInOrLoggingOutWithRegisterTransition =
        LiveAnimationNavigationFlagsManager
            .isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation
            .value &&
        ((goingTo == Routes.registerScreen &&
                comingFrom != Routes.rememberMeScreen) ||
            goingTo == Routes.rememberMeScreen);

    if (isReturningFromResetPasswordToRegister ||
        isLoggingInOrLoggingOutWithRegisterTransition) {
      slideInBeginOffset(const Offset(-1, 0));
      slideOutEndOffset(const Offset(1, 0));
    }
  }
}
