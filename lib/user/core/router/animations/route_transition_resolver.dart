import 'dart:ui';

import '../../../modules/authentication/core/routes/authentication_route_paths.dart';
import '../../../modules/on_boarding/core/routes/on_boarding_route_paths.dart';
import '../route_paths.dart';
import 'route_animation_flags.dart';

class RouteTransitionOffsets {
  final Offset incomingStartOffset;
  final Offset outgoingEndOffset;

  const RouteTransitionOffsets({
    required this.incomingStartOffset,
    required this.outgoingEndOffset,
  });
}

class RouteTransitionResolver {
  static const Set<String> startupAndAuthenticationPaths = {
    RoutePaths.splashScreen,
    AuthenticationRoutePaths.registerScreen,
    AuthenticationRoutePaths.forgetPasswordScreen,
    AuthenticationRoutePaths.resetPasswordScreen,
    AuthenticationRoutePaths.rememberMeScreen,
    AuthenticationRoutePaths.verifyOtpScreen,
  };

  static const RouteTransitionOffsets defaultOffsets = RouteTransitionOffsets(
    incomingStartOffset: Offset(1, 0),
    outgoingEndOffset: Offset(-1, 0),
  );

  static const RouteTransitionOffsets authenticationOffsets =
      RouteTransitionOffsets(
        incomingStartOffset: Offset(-1, 0),
        outgoingEndOffset: Offset(1, 0),
      );

  static const RouteTransitionOffsets onboardingOffsets =
      RouteTransitionOffsets(
        incomingStartOffset: Offset(0, 1),
        outgoingEndOffset: Offset.zero,
      );

  static RouteTransitionOffsets resolve({
    required String? goingTo,
    required String? comingFrom,
  }) {
    RouteTransitionOffsets transitionOffsets = defaultOffsets;

    final bool isLoginOrLogoutToAuthentication =
        RouteAnimationFlagsManager.isLoginOrLogoutTransition &&
        ((goingTo == AuthenticationRoutePaths.registerScreen &&
                comingFrom != AuthenticationRoutePaths.rememberMeScreen) ||
            goingTo == AuthenticationRoutePaths.rememberMeScreen);
    if (RouteAnimationFlagsManager.isOpeningRegisterFromOnboarding) {
      transitionOffsets = onboardingOffsets;
    }

    if (isLoginOrLogoutToAuthentication) {
      transitionOffsets = authenticationOffsets;
    }

    final bool isLeavingOnboardingForAnApplicationPath =
        !RouteAnimationFlagsManager.isGuestTransition &&
        !RouteAnimationFlagsManager.isLoginOrLogoutTransition &&
        !startupAndAuthenticationPaths.contains(goingTo) &&
        comingFrom == OnBoardingRoutePaths.onBoardingScreen;
    if (isLeavingOnboardingForAnApplicationPath) {
      transitionOffsets = onboardingOffsets;
    }

    return transitionOffsets;
  }
}
