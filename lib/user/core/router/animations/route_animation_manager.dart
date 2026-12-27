import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../app_navigator_observer.dart';
import 'circular_reveal_clipper.dart';
import 'route_animation_flags.dart';
import 'route_transition_resolver.dart';
import '../../../modules/splash/core/routes/splash_route_paths.dart';

class RouteAnimationManager {
  static const Duration transitionDuration = Duration(milliseconds: 4000);

  static CustomTransitionPage buildTransitionPage({required GoRouterState state, required Widget child, bool animateIncomingPage = true}) {
    return CustomTransitionPage(
      name: state.name ?? state.matchedLocation,
      key: state.pageKey,
      fullscreenDialog: false,
      transitionDuration: animateIncomingPage ? transitionDuration : Duration.zero,
      reverseTransitionDuration: transitionDuration,
      child: child,
      transitionsBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
        final String? destinationPath = navTracker.toPath;
        final String? sourcePath = navTracker.fromPath;

        if (animation.status == AnimationStatus.forward || animation.status == AnimationStatus.reverse) {
          RouteAnimationFlagsManager.resetTransitionFlagsWhenAnimationEnds(animation);
        }

        // this is fixed animation and is responsible for circle up slide screen
        if (animateIncomingPage && sourcePath == SplashRoutePaths.splashScreen) {
          return AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (context, child) {
              return ClipPath(
                clipper: CircularRevealClipper(revealPercent: animation.value),
                child: child,
              );
            },
          );
        }

        final RouteTransitionOffsets routeTransitionOffsets = RouteTransitionResolver.resolveRouteTransitionOffsets(destinationPath: destinationPath, sourcePath: sourcePath);
        final Animation<Offset> outgoingPageSlideAnimation = Tween<Offset>(begin: Offset.zero, end: routeTransitionOffsets.outgoingEndOffset).chain(CurveTween(curve: Curves.easeInOut)).animate(secondaryAnimation);
        final bool animatePageMotion = animateIncomingPage || animation.status == AnimationStatus.reverse;
        final Offset incomingPageStartOffset = animatePageMotion ? routeTransitionOffsets.incomingStartOffset : Offset.zero;
        final Animation<Offset> incomingPageSlideAnimation = Tween<Offset>(begin: incomingPageStartOffset, end: Offset.zero).chain(CurveTween(curve: Curves.easeInOut)).animate(animation);

        return SlideTransition(
          position: incomingPageSlideAnimation,
          child: SlideTransition(position: outgoingPageSlideAnimation, child: child),
        );
      },
    );
  }
}
