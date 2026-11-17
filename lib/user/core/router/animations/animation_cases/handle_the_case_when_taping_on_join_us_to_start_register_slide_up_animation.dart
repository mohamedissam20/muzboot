import 'dart:ui';

import 'all_animation_cases.dart';
import 'live_animation_navigation_flags.dart';

class HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation extends AllAnimationCases{
  HandleTheCaseWhenTapingOnJoinUsToStartRegisterSlideUpAnimation({required super.goingTo,required super.comingFrom, required super.slideInBeginOffset, required super.slideOutEndOffset}){
    if(LiveAnimationNavigationFlagsManager.isTapingOnJoinUsToStartRegisterSlideUpAnimation.value){
      slideInBeginOffset(const Offset(0, 1));
    }
  }
}