import 'dart:ui';

import '../../routes.dart';
import 'all_animation_cases.dart';
import 'live_animation_navigation_flags.dart';

class HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout extends AllAnimationCases {
  HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout({required super.goingTo, required super.comingFrom, required super.slideInBeginOffset, required super.slideOutEndOffset}) {
    if ((comingFrom == Routes.resetPasswordScreen && goingTo == Routes.registerScreen) ||
        (LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.value && ((goingTo == Routes.registerScreen && comingFrom != Routes.rememberMeScreen) || goingTo == Routes.rememberMeScreen))) {
      slideInBeginOffset(const Offset(-1, 0));
      slideOutEndOffset(const Offset(1, 0));
    }
  }
}
