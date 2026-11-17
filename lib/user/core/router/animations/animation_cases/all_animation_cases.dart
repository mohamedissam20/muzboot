import 'dart:ui';

import 'handle_the_case_when_come_from_reset_password_screen_to_register_screen_and_come_back_animation_when_logout.dart';
import 'handle_the_case_when_taping_on_join_us_to_start_register_slide_up_animation.dart';
import 'handle_the_case_when_the_user_is_guest_and_press_join_us_button.dart';

class AllAnimationCases {
  final String? goingTo;
  final String? comingFrom;
  final void Function(Offset?) slideInBeginOffset;
  final void Function(Offset?) slideOutEndOffset;

  AllAnimationCases({this.goingTo, this.comingFrom, required this.slideInBeginOffset, required this.slideOutEndOffset}){
    HandleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout(goingTo: goingTo, comingFrom: comingFrom, slideInBeginOffset: slideInBeginOffset, slideOutEndOffset: slideOutEndOffset);
    HandleTheCaseWhenTheUserIsGuestAndPressJoinUsButton(goingTo: goingTo, comingFrom: comingFrom, slideInBeginOffset: slideInBeginOffset, slideOutEndOffset: slideOutEndOffset);
    HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation(goingTo: goingTo, comingFrom: comingFrom, slideInBeginOffset: slideInBeginOffset, slideOutEndOffset: slideOutEndOffset);
  }
}