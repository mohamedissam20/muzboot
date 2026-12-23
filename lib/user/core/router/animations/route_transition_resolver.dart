import 'dart:ui';
import 'route_animation_flags.dart';

class RouteTransitionOffsets {
  final Offset incomingStartOffset;
  final Offset outgoingEndOffset;

  const RouteTransitionOffsets({required this.incomingStartOffset, required this.outgoingEndOffset});
}

class RouteTransitionResolver {
  static const RouteTransitionOffsets newPageEntersFromRightAndCurrentPageExitsToLeftOffsets = RouteTransitionOffsets(incomingStartOffset: Offset(1, 0), outgoingEndOffset: Offset(-1, 0));

  static const RouteTransitionOffsets newPageEntersFromLeftAndCurrentPageExitsToRightOffsets = RouteTransitionOffsets(incomingStartOffset: Offset(-1, 0), outgoingEndOffset: Offset(1, 0));

  static const RouteTransitionOffsets newPageEntersFromBottomAndCurrentPageStaysStillOffsets = RouteTransitionOffsets(incomingStartOffset: Offset(0, 1), outgoingEndOffset: Offset.zero);

  static RouteTransitionOffsets resolveRouteTransitionOffsets({required String? destinationPath, required String? sourcePath}) {
    RouteTransitionOffsets routeTransitionOffsets;

    if (RouteAnimationFlagsManager.isOpeningRegisterInGuestMode) {
      routeTransitionOffsets = newPageEntersFromBottomAndCurrentPageStaysStillOffsets;
    } else if (RouteAnimationFlagsManager.isLogOut) {
      routeTransitionOffsets = newPageEntersFromLeftAndCurrentPageExitsToRightOffsets;
    } else if(RouteAnimationFlagsManager.isCancelingSlideUpRegisterScreenSuggestion){
      routeTransitionOffsets = newPageEntersFromBottomAndCurrentPageStaysStillOffsets;
    } else {
      routeTransitionOffsets = newPageEntersFromRightAndCurrentPageExitsToLeftOffsets;
    }

    return routeTransitionOffsets;
  }
}
