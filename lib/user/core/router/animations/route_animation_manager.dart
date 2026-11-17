import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_navigator_observer.dart';
import '../route_paths.dart';
import 'animation_cases/all_animation_cases.dart';
import 'live_animation_navigation_flags.dart';

export 'circular_reveal_clipper.dart';

class RouteAnimationManager {
  static const Duration transitionDuration = Duration(milliseconds: 300);

  static CustomTransitionPage buildTransitionPage({
    required GoRouterState state,
    required Widget child,
  }) {
    final AllAnimationCases allAnimationCases = AllAnimationCases();

    return CustomTransitionPage(
      name: state.name ?? state.matchedLocation,
      key: state.pageKey,
      fullscreenDialog: false,
      transitionDuration: transitionDuration,
      child: child,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            Offset? slideInBeginOffset;
            Offset? slideOutEndOffset;

            final String? goingTo = navTracker.toPath;
            final String? comingFrom = navTracker.fromPath;
            final bool isCurrentRoute =
                ModalRoute.of(context)?.isCurrent ?? false;

            if (isCurrentRoute) {
              LiveAnimationNavigationFlagsManager.resetLiveAnimationNavigationFlagsAfterAnimation(
                animation,
              );
            }

            if (comingFrom != RoutePaths.splashScreen) {
              allAnimationCases.apply(
                goingTo: goingTo,
                comingFrom: comingFrom,
                slideInBeginOffset: (Offset offset) {
                  slideInBeginOffset ??= offset;
                },
                slideOutEndOffset: (Offset offset) {
                  slideOutEndOffset = offset;
                },
              );
            }

            final Animation<Offset> slideOut =
                Tween<Offset>(
                      begin: Offset.zero,
                      end: slideOutEndOffset ?? const Offset(-1, 0),
                    )
                    .chain(CurveTween(curve: Curves.easeInOut))
                    .animate(secondaryAnimation);

            final Animation<Offset> slideIn = Tween<Offset>(
              begin: slideInBeginOffset ?? const Offset(1, 0),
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
