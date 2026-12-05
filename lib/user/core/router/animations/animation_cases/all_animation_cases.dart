import 'dart:ui';

import '../../route_paths.dart';
import 'handle_the_case_when_cancel_slide_up_join_us_offer.dart';
import 'handle_the_case_when_come_from_reset_password_screen_to_register_screen_and_come_back_animation_when_logout.dart';
import 'handle_the_case_when_taping_on_join_us_to_start_register_slide_up_animation.dart';
import 'handle_the_case_when_the_user_is_guest_and_press_join_us_button.dart';

class AllAnimationCases {
  const AllAnimationCases();

  static const Set<String> authScreensWhichCanMoveFromItToRegisterScreen = {
    RoutePaths.onBoardingScreen,
    RoutePaths.splashScreen,
    RoutePaths.registerScreen,
    RoutePaths.checkMailScreen,
    RoutePaths.checkPhoneScreen,
    RoutePaths.createAccountScreen,
    RoutePaths.forgetPasswordScreen,
    RoutePaths.resetPasswordScreen,
    RoutePaths.rememberMeScreen,
  };

  final HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout handleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout = const HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout();
  final HandleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton handleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton = const HandleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton();
  final HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation handleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation = const HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation();
  // final HandleTheCaseWhenCancelSlideUpJoinUsOffer handleTheCaseWhenCancelSlideUpJoinUsOffer= const HandleTheCaseWhenCancelSlideUpJoinUsOffer();

  void apply({required String? goingTo, required String? comingFrom, required void Function(Offset) slideInBeginOffset, required void Function(Offset) slideOutEndOffset}) {
    handleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout.apply(goingTo: goingTo, comingFrom: comingFrom, slideInBeginOffset: slideInBeginOffset, slideOutEndOffset: slideOutEndOffset);
    handleTheCaseWhichIsResponsibleForFixingBackgroundWhenTheUserIsGuestAndPressJoinUsButton.apply(goingTo: goingTo, comingFrom: comingFrom, slideOutEndOffset: slideOutEndOffset, authScreensWhichCanMoveFromItToRegisterScreen : authScreensWhichCanMoveFromItToRegisterScreen);
    handleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation.apply(slideInBeginOffset: slideInBeginOffset,slideOutEndOffset: slideOutEndOffset);
    // handleTheCaseWhenCancelSlideUpJoinUsOffer.apply(goingTo: goingTo,comingFrom: comingFrom, slideOutEndOffset: slideOutEndOffset,authScreensWhichCanMoveFromItToRegisterScreen: authScreensWhichCanMoveFromItToRegisterScreen);
  }
}
