import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

// import 'animations/route_animation_flags.dart';
import 'app_navigator_observer.dart';
import '../../modules/splash/core/routes/splash_route_paths.dart';

class RouteSessionResetManager {
  static final ValueNotifier<int> session = ValueNotifier<int>(0);

  static String nextInitialLocation = SplashRoutePaths.splashScreen;
  static Object? nextInitialExtra;
  static int? cachedSessionId;
  static GoRouter? cachedRouter;

  static void resetTo(String location, {Object? extra}) {
    final String? currentPath = navTracker.toPath;
    final String targetPath = Uri.parse(location).path;

    // RouteAnimationFlagsManager.detachTransitionFlagResetListener();
    navTracker.fromPath = currentPath;
    navTracker.toPath = targetPath;
    nextInitialLocation = location;
    nextInitialExtra = extra;
    session.value++;
  }

  static GoRouter createRouter({
    required GoRouter Function(String initialLocation, Object? initialExtra)
    buildRouter,
  }) {
    final int sessionId = session.value;

    if (cachedRouter != null && cachedSessionId == sessionId) {
      return cachedRouter!;
    }

    cachedRouter?.dispose();
    cachedRouter = null;
    cachedSessionId = sessionId;

    final String initialLocation = nextInitialLocation;
    final Object? initialExtra = consumeInitialExtra();

    cachedRouter = buildRouter(initialLocation, initialExtra);
    return cachedRouter!;
  }

  static Object? consumeInitialExtra() {
    final Object? initialExtra = nextInitialExtra;
    nextInitialExtra = null;
    return initialExtra;
  }
}
