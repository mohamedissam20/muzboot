import 'package:material_ui/material_ui.dart';

import '../router/app_navigator_observer.dart';

/// Calls [onRouteReturn] when a route above this route in the root navigator is popped.
class RouteReturnListener extends StatefulWidget {
  final VoidCallback onRouteReturn;
  final Widget child;

  const RouteReturnListener({super.key, required this.onRouteReturn, required this.child});

  @override
  State<RouteReturnListener> createState() => RouteReturnListenerState();
}

class RouteReturnListenerState extends State<RouteReturnListener> with RouteAware {
  PageRoute<dynamic>? subscribedRoute;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    final PageRoute<dynamic>? pageRoute = route is PageRoute<dynamic> ? route : null;

    if (pageRoute == subscribedRoute) {
      return;
    }

    rootObserver.unsubscribe(this);
    subscribedRoute = pageRoute;

    if (pageRoute != null) {
      rootObserver.subscribe(this, pageRoute);
    }
  }

  @override
  void didPopNext() {
    widget.onRouteReturn();
  }

  @override
  void dispose() {
    rootObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
