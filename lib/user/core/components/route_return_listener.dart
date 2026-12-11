import 'package:material_ui/material_ui.dart';

/// Calls [onRouteReturn] when the supplied observer reports a route above this
/// page being popped.
class RouteReturnListener extends StatefulWidget {
  final RouteObserver<PageRoute<dynamic>> routeObserver;
  final VoidCallback onRouteReturn;
  final Widget child;

  const RouteReturnListener({
    super.key,
    required this.routeObserver,
    required this.onRouteReturn,
    required this.child,
  });

  @override
  State<RouteReturnListener> createState() => RouteReturnListenerState();
}

class RouteReturnListenerState extends State<RouteReturnListener>
    with RouteAware {
  PageRoute<dynamic>? subscribedRoute;
  RouteObserver<PageRoute<dynamic>>? subscribedObserver;

  void subscribeToCurrentRoute() {
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    final PageRoute<dynamic>? pageRoute = route is PageRoute<dynamic>
        ? route
        : null;
    final RouteObserver<PageRoute<dynamic>>? previousObserver =
        subscribedObserver;

    if (pageRoute == subscribedRoute &&
        widget.routeObserver == previousObserver) {
      return;
    }

    previousObserver?.unsubscribe(this);
    subscribedRoute = pageRoute;
    subscribedObserver = widget.routeObserver;

    if (pageRoute != null) {
      widget.routeObserver.subscribe(this, pageRoute);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    subscribeToCurrentRoute();
  }

  @override
  void didUpdateWidget(covariant RouteReturnListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeObserver != widget.routeObserver) {
      subscribeToCurrentRoute();
    }
  }

  @override
  void didPopNext() {
    widget.onRouteReturn();
  }

  @override
  void dispose() {
    subscribedObserver?.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
