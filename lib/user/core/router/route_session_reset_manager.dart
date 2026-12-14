import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'animations/live_animation_navigation_flags.dart';
import 'animations/route_animation_manager.dart';
import 'app_navigator_observer.dart';
import 'route_paths.dart';

class RouteSessionResetTransition {
  final ui.Image? outgoingFrame;
  final String? fromPath;
  final String toPath;
  final Offset slideInBeginOffset;
  final Offset slideOutEndOffset;

  const RouteSessionResetTransition({
    required this.outgoingFrame,
    required this.fromPath,
    required this.toPath,
    required this.slideInBeginOffset,
    required this.slideOutEndOffset,
  });
}

class RouteSessionResetManager {
  static final ValueNotifier<int> session = ValueNotifier<int>(0);

  static String nextInitialLocation = RoutePaths.splashScreen;
  static Object? nextInitialExtra;
  static int resetRequestSequence = 0;

  static String? Function()? currentPathProvider;
  static Future<ui.Image?> Function()? captureCurrentFrame;
  static void Function(RouteSessionResetTransition transition)? startTransition;

  static Object? consumeInitialExtra() {
    final Object? extra = nextInitialExtra;
    nextInitialExtra = null;
    return extra;
  }

  static void resetTo(String location, {Object? extra}) {
    final int requestSequence = ++resetRequestSequence;
    final String? currentPath = currentPathProvider?.call();
    final String? fromPath = currentPath ?? navTracker.toPath;

    unawaited(
      applyReset(
        requestSequence: requestSequence,
        fromPath: fromPath,
        location: location,
        extra: extra,
      ),
    );
  }

  static Future<void> applyReset({
    required int requestSequence,
    required String? fromPath,
    required String location,
    required Object? extra,
  }) async {
    ui.Image? outgoingFrame;
    final Future<ui.Image?> Function()? captureFrame = captureCurrentFrame;

    if (captureFrame != null) {
      try {
        outgoingFrame = await captureFrame();
      } catch (error, stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'route session reset transition',
          ),
        );
      }
    }

    if (requestSequence != resetRequestSequence) {
      outgoingFrame?.dispose();
      return;
    }

    final String destinationPath = Uri.parse(location).path;
    final SlideInAndSlideOutOffsets slideOffsets =
        RouteAnimationManager.resolveTransitionOffsets(
          goingTo: destinationPath,
          comingFrom: fromPath,
          allAnimationCases: RouteAnimationManager.animationCases,
        );
    final Offset slideOutEndOffset = fromPath == RoutePaths.splashScreen
        ? Offset.zero
        : slideOffsets.slideOutEndOffset;
    final RouteSessionResetTransition transition = RouteSessionResetTransition(
      outgoingFrame: outgoingFrame,
      fromPath: fromPath,
      toPath: destinationPath,
      slideInBeginOffset: slideOffsets.slideInBeginOffset,
      slideOutEndOffset: slideOutEndOffset,
    );

    navTracker.fromPath = fromPath;
    navTracker.toPath = destinationPath;
    nextInitialLocation = location;
    nextInitialExtra = extra;

    final void Function(RouteSessionResetTransition transition)?
    transitionStarter = startTransition;
    if (transitionStarter == null) {
      outgoingFrame?.dispose();
    } else {
      LiveAnimationNavigationFlagsManager.isRouteSessionResetTransitionActive =
          true;
      try {
        transitionStarter(transition);
        outgoingFrame = null;
      } catch (error, stackTrace) {
        LiveAnimationNavigationFlagsManager
                .isRouteSessionResetTransitionActive =
            false;
        outgoingFrame?.dispose();
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'route session reset transition',
          ),
        );
      }
    }

    session.value++;
  }

  static void clearTransitionHost() {
    captureCurrentFrame = null;
    startTransition = null;
  }

  static Widget buildResetIncomingTransition({
    required Animation<double> animation,
    required String? comingFrom,
    required Offset beginOffset,
    required Widget child,
  }) {
    if (comingFrom == RoutePaths.splashScreen) {
      return AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (BuildContext context, Widget? child) {
          return ClipPath(
            clipper: CircularRevealClipper(revealPercent: animation.value),
            child: child,
          );
        },
      );
    }

    return SlideTransition(
      position: RouteAnimationManager.buildSlideInAnimation(
        animation: animation,
        beginOffset: beginOffset,
      ),
      child: child,
    );
  }

  static Widget buildResetOutgoingTransition({
    required Animation<double> animation,
    required Offset endOffset,
    required Widget child,
  }) {
    return SlideTransition(
      position: RouteAnimationManager.buildSlideOutAnimation(
        animation: animation,
        endOffset: endOffset,
      ),
      child: child,
    );
  }
}

class RouteSessionResetTransitionHost extends StatefulWidget {
  final Widget child;

  const RouteSessionResetTransitionHost({super.key, required this.child});

  @override
  RouteSessionResetTransitionHostState createState() =>
      RouteSessionResetTransitionHostState();
}

class RouteSessionResetTransitionHostState
    extends State<RouteSessionResetTransitionHost>
    with SingleTickerProviderStateMixin {
  final GlobalKey resetCaptureBoundaryKey = GlobalKey();

  late final AnimationController resetTransitionController;
  RouteSessionResetTransition? activeTransition;

  @override
  void initState() {
    super.initState();
    resetTransitionController = AnimationController(
      vsync: this,
      duration: RouteAnimationManager.transitionDuration,
    );
    resetTransitionController.addStatusListener(onTransitionStatusChanged);
    RouteSessionResetManager.captureCurrentFrame = captureCurrentFrame;
    RouteSessionResetManager.startTransition = startTransition;
  }

  Future<ui.Image?> captureCurrentFrame() async {
    final BuildContext? captureContext = resetCaptureBoundaryKey.currentContext;
    if (captureContext == null) return null;

    final RenderObject? renderObject = captureContext.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;

    try {
      return await renderObject.toImage(
        pixelRatio: View.of(captureContext).devicePixelRatio,
      );
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'route session reset transition',
        ),
      );
      return null;
    }
  }

  void startTransition(RouteSessionResetTransition transition) {
    if (!mounted) {
      LiveAnimationNavigationFlagsManager.isRouteSessionResetTransitionActive =
          false;
      transition.outgoingFrame?.dispose();
      return;
    }

    final RouteSessionResetTransition? previousTransition = activeTransition;
    activeTransition = null;
    resetTransitionController.stop(canceled: false);
    if (transition.outgoingFrame == null) {
      resetTransitionController.value = 1;
      previousTransition?.outgoingFrame?.dispose();
      LiveAnimationNavigationFlagsManager.resetAfterRouteSessionTransitionDisposal();
      setState(() {
        activeTransition = null;
      });
      return;
    }

    resetTransitionController.value = 0;
    previousTransition?.outgoingFrame?.dispose();

    setState(() {
      activeTransition = transition;
    });

    WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
      if (!mounted || !identical(activeTransition, transition)) return;

      LiveAnimationNavigationFlagsManager.isRouteSessionResetTransitionActive =
          false;
      LiveAnimationNavigationFlagsManager.resetLiveAnimationNavigationFlagsAfterAnimation(
        resetTransitionController,
      );
      resetTransitionController.forward();
    });
  }

  void onTransitionStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;

    final RouteSessionResetTransition? completedTransition = activeTransition;
    if (completedTransition == null) return;

    LiveAnimationNavigationFlagsManager.isRouteSessionResetTransitionActive =
        false;
    setState(() {
      activeTransition = null;
    });
    completedTransition.outgoingFrame?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RouteSessionResetTransition? transition = activeTransition;

    return RepaintBoundary(
      key: resetCaptureBoundaryKey,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AbsorbPointer(
            absorbing: transition != null,
            child: transition == null
                ? widget.child
                : RouteSessionResetManager.buildResetIncomingTransition(
                    animation: resetTransitionController,
                    comingFrom: transition.fromPath,
                    beginOffset: transition.slideInBeginOffset,
                    child: widget.child,
                  ),
          ),
          if (transition?.outgoingFrame != null)
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: RouteSessionResetManager.buildResetOutgoingTransition(
                    animation: resetTransitionController,
                    endOffset: transition!.slideOutEndOffset,
                    child: RawImage(
                      image: transition.outgoingFrame,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    RouteSessionResetManager.clearTransitionHost();
    LiveAnimationNavigationFlagsManager.resetAfterRouteSessionTransitionDisposal();
    activeTransition?.outgoingFrame?.dispose();
    resetTransitionController
      ..removeStatusListener(onTransitionStatusChanged)
      ..dispose();
    super.dispose();
  }
}
