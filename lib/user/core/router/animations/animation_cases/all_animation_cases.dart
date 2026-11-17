import 'dart:ui';

import 'handle_the_case_when_come_from_reset_password_screen_to_register_screen_and_come_back_animation_when_logout.dart';
import 'handle_the_case_when_taping_on_join_us_to_start_register_slide_up_animation.dart';
import 'handle_the_case_when_the_user_is_guest_and_press_join_us_button.dart';

class AllAnimationCases {
  final HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout
  resetPasswordAndRegisterCase =
      const HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout();
  final HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton guestJoinUsCase =
      const HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton();
  final HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation
  joinUsSlideUpCase =
      const HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation();

  void apply({
    required String? goingTo,
    required String? comingFrom,
    required void Function(Offset) slideInBeginOffset,
    required void Function(Offset) slideOutEndOffset,
  }) {
    resetPasswordAndRegisterCase.apply(
      goingTo: goingTo,
      comingFrom: comingFrom,
      slideInBeginOffset: slideInBeginOffset,
      slideOutEndOffset: slideOutEndOffset,
    );
    guestJoinUsCase.apply(
      goingTo: goingTo,
      comingFrom: comingFrom,
      slideOutEndOffset: slideOutEndOffset,
    );
    joinUsSlideUpCase.apply(slideInBeginOffset: slideInBeginOffset);
  }
}
