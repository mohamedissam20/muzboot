import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/router/animations/animation_cases/live_animation_navigation_flags.dart';

import '../app_navigator_observer.dart';
import '../routes.dart';
import 'animation_cases/all_animation_cases.dart';

class RouteAnimationManager {
  static const Duration transitionDuration = Duration(milliseconds: 300);

  static CustomTransitionPage buildTransitionPage({required GoRouterState state, required Widget child}) {
    return CustomTransitionPage(
      name: state.name ?? state.matchedLocation,
      key: state.pageKey,
      fullscreenDialog: false,
      transitionDuration: transitionDuration,
      child: child,
      transitionsBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
        Offset? slideInBeginOffset;
        Offset? slideOutEndOffset;

        final String? goingTo = navTracker.toPath;
        final String? comingFrom = navTracker.fromPath;

        // this is fixed animation and is responsible for circle up slide screen
        if (comingFrom == Routes.splashScreen) {
          final Animation<Offset> slideOut = Tween<Offset>(
            begin: Offset.zero,
            end: slideOutEndOffset ?? const Offset(-1, 0),
          ).chain(CurveTween(curve: Curves.easeInOut)).animate(secondaryAnimation);

          final Animation<Offset> slideIn = Tween<Offset>(
            begin: slideInBeginOffset ?? const Offset(1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeInOut)).animate(animation);

          return SlideTransition(
            position: slideIn,
            child: SlideTransition(position: slideOut, child: child),
          );
        }

        LiveAnimationNavigationFlagsManager.resetLiveAnimationNavigationFlagsAfterAnimation(animation);

        AllAnimationCases(
          goingTo: goingTo,
          comingFrom: comingFrom,
          slideInBeginOffset: (Offset? offset) {
            slideInBeginOffset ??= offset;
          },
          slideOutEndOffset: (Offset? offset) {
            slideOutEndOffset = offset;
          },
        );

        final Animation<Offset> slideOut = Tween<Offset>(
          begin: Offset.zero,
          end: slideOutEndOffset ?? const Offset(-1, 0),
        ).chain(CurveTween(curve: Curves.easeInOut)).animate(secondaryAnimation);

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
class CircularRevealClipper extends CustomClipper<Path> {
  final double revealPercent;

  CircularRevealClipper({required this.revealPercent});

  @override
  Path getClip(Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double maxRadius = sqrt(
      size.width * size.width + size.height * size.height,
    );
    final double radius = maxRadius * revealPercent;

    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(CircularRevealClipper oldClipper) {
    return oldClipper.revealPercent != revealPercent;
  }
}