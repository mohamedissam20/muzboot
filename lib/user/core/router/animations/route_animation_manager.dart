import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../app_navigator_observer.dart';
import '../../../modules/authentication/core/routes/authentication_route_paths.dart';
import '../route_paths.dart';
import 'circular_reveal_clipper.dart';
import 'route_animation_flags.dart';
import 'route_transition_resolver.dart';

class RouteAnimationManager {
  static const Duration transitionDuration = Duration(milliseconds: 4000);

  static CustomTransitionPage buildTransitionPage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage(
      name: state.name ?? state.matchedLocation,
      key: state.pageKey,
      fullscreenDialog: false,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: transitionDuration,
      child: child,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final String? goingTo = navTracker.toPath;
            final String? comingFrom = navTracker.fromPath;

            if (goingTo == RoutePaths.invalidRouteExtraScreen) return child;

            final bool isCurrentRoute =
                ModalRoute.of(context)?.isCurrent ?? false;
            if (isCurrentRoute) {
              RouteAnimationFlagsManager.resetFlagsAfterAnimation(animation);
            }

            // this is fixed animation and is responsible for circle up slide screen
            if (comingFrom == AuthenticationRoutePaths.splashScreen) {
              return AnimatedBuilder(
                animation: animation,
                child: child,
                builder: (context, child) {
                  return ClipPath(
                    clipper: CircularRevealClipper(
                      revealPercent: animation.value,
                    ),
                    child: child,
                  );
                },
              );
            }

            final RouteTransitionOffsets transitionOffsets =
                RouteTransitionResolver.resolve(
                  goingTo: goingTo,
                  comingFrom: comingFrom,
                );
            final Animation<Offset> slideOut =
                Tween<Offset>(
                      begin: Offset.zero,
                      end: transitionOffsets.outgoingEndOffset,
                    )
                    .chain(CurveTween(curve: Curves.easeInOut))
                    .animate(secondaryAnimation);
            final Animation<Offset> slideIn = Tween<Offset>(
              begin: transitionOffsets.incomingStartOffset,
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeInOut)).animate(animation);

            return SlideTransition(
              position: slideIn,
              child: SlideTransition(position: slideOut, child: child),
            );
          },
    );
  }
}
