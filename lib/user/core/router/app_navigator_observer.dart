import 'package:material_ui/material_ui.dart';

class NavTracker {
  String? fromPath;
  String? toPath;

  void update({required String? from, required String? to}) {
    if (from == to) return;

    fromPath = from;
    toPath = to;

    print(fromPath);
    print(toPath);
  }
}

final NavTracker navTracker = NavTracker();

class AppNavigatorObserver extends RouteObserver<PageRoute<dynamic>> {
  String? path(Route<dynamic>? route) {
    return route?.settings.name;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) {
      navTracker.update(from: path(previousRoute), to: path(route));
    }

    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    navTracker.update(from: path(route), to: path(previousRoute));
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    navTracker.update(from: path(oldRoute), to: path(newRoute));
  }
}

final AppNavigatorObserver rootObserver = AppNavigatorObserver();
