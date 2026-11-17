import 'dart:ui';

import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation {
  HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation({
    required void Function(Offset?) slideInBeginOffset,
  }) {
    if (LiveAnimationNavigationFlagsManager
        .isTapingOnJoinUsToStartRegisterSlideUpAnimation
        .value) {
      slideInBeginOffset(const Offset(0, 1));
    }
  }
}
