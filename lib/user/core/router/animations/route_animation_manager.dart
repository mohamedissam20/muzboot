import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../app_navigator_observer.dart';
import '../route_paths.dart';
import 'animation_cases/all_animation_cases.dart';
import 'circular_reveal_clipper.dart';
import 'live_animation_navigation_flags.dart';

export 'circular_reveal_clipper.dart';

class SlideInAndSlideOutOffsets {
  final Offset slideInBeginOffset;
  final Offset slideOutEndOffset;

  SlideInAndSlideOutOffsets({
    required this.slideInBeginOffset,
    required this.slideOutEndOffset,
  });
}

class RouteAnimationManager {
  static const Duration transitionDuration = Duration(milliseconds: 4000);
  static const AllAnimationCases animationCases = AllAnimationCases();

  static SlideInAndSlideOutOffsets _resolveAnimations({
    required String? goingTo,
    required String? comingFrom,
    required AllAnimationCases allAnimationCases,
  }) {
    Offset? slideInBeginOffset;
    Offset? slideOutEndOffset;
    allAnimationCases.apply(
      goingTo: goingTo,
      comingFrom: comingFrom,
      slideInBeginOffset: (Offset offset) {
        slideInBeginOffset = offset;
      },
      slideOutEndOffset: (Offset offset) {
        slideOutEndOffset = offset;
      },
    );

    return SlideInAndSlideOutOffsets(
      slideInBeginOffset: slideInBeginOffset ?? const Offset(1, 0),
      slideOutEndOffset: slideOutEndOffset ?? const Offset(-1, 0),
    );
  }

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
            final bool isCurrentRoute =
                ModalRoute.of(context)?.isCurrent ?? false;

            if (isCurrentRoute) {
              LiveAnimationNavigationFlagsManager.resetLiveAnimationNavigationFlagsAfterAnimation(
                animation,
              );
            }

            // this is fixed animation and is responsible for circle up slide screen
            if (comingFrom == RoutePaths.splashScreen) {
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

            final SlideInAndSlideOutOffsets slideOffsets =
                RouteAnimationManager._resolveAnimations(
                  goingTo: goingTo,
                  comingFrom: comingFrom,
                  allAnimationCases: animationCases,
                );

            final Animation<Offset> slideOut =
                Tween<Offset>(
                      begin: Offset.zero,
                      end: slideOffsets.slideOutEndOffset,
                    )
                    .chain(CurveTween(curve: Curves.easeInOut))
                    .animate(secondaryAnimation);
            final Animation<Offset> slideIn = Tween<Offset>(
              begin: slideOffsets.slideInBeginOffset,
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
