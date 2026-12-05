import 'dart:ui';

import '../live_animation_navigation_flags.dart';

class HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation {
  const HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation();

  void apply({required void Function(Offset) slideInBeginOffset,required void Function(Offset) slideOutEndOffset}) {
    if (LiveAnimationNavigationFlagsManager.isTapingOnJoinUsToStartRegisterSlideUpAnimation.value) {
      slideInBeginOffset(const Offset(0, 1));
      slideOutEndOffset(const Offset(0, 0));
    }
  }
}
