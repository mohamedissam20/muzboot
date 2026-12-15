import 'package:material_ui/material_ui.dart';

class NavTracker {
  String? fromPath;
  String? toPath;

  void update({required String? from, required String? to}) {
    if (from == to) return;

    fromPath = from;
    toPath = to;
  }
}

final NavTracker navTracker = NavTracker();

class AppNavigatorObserver extends RouteObserver<PageRoute<dynamic>> {
  String? path(Route<dynamic>? route) {
    return route?.settings.name;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute<dynamic> && previousRoute is PageRoute<dynamic>) {
      navTracker.update(from: path(previousRoute), to: path(route));
    }

    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute<dynamic>) {
      navTracker.update(from: path(route), to: path(previousRoute));
    }

    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute is PageRoute<dynamic> && oldRoute is PageRoute<dynamic>) {
      navTracker.update(from: path(oldRoute), to: path(newRoute));
    }
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}

final AppNavigatorObserver rootObserver = AppNavigatorObserver();
