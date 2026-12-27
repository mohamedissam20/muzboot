import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/modules/application/core/routes/application_routes.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_routes.dart';
import 'package:shopping/user/modules/on_boarding/core/routes/on_boarding_routes.dart';
import 'package:shopping/user/modules/splash/core/routes/splash_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/dependency_injection/injection_container.dart' as user_di;

import 'app_navigator_observer.dart';
import 'animations/route_animation_manager.dart';
import 'route_session_reset_manager.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';

class Routes {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static const String checkPhoneScreen = RoutePaths.checkPhoneScreen;
  static const String homeScreen = ApplicationRoutePaths.homeScreen;
  static const String favouriteScreen = ApplicationRoutePaths.favouriteScreen;
  static const String editProfileScreen =
      ApplicationRoutePaths.editProfileScreen;
  static const String brandsScreen = ApplicationRoutePaths.brandsScreen;
  static const String brandItemsScreen = ApplicationRoutePaths.brandItemsScreen;
  static const String cartScreen = ApplicationRoutePaths.cartScreen;
  static const String chatScreen = ApplicationRoutePaths.chatScreen;
  static const String chatDetailsScreen =
      ApplicationRoutePaths.chatDetailsScreen;

  static GoRouter createRouter() {
    return RouteSessionResetManager.createRouter(
      buildRouter: buildRouterForSession,
    );
  }

  static GoRouter buildRouterForSession(String initialLoc, Object? initialEx) {
    final AppNavigatorObserver rootNavigatorObserver = AppNavigatorObserver();

    return GoRouter(
      initialLocation: initialLoc,
      initialExtra: initialEx,
      navigatorKey: rootNavigatorKey,
      observers: [rootNavigatorObserver],
      routes: [
        SplashRoutes.route(serviceLocator: user_di.sl),
        OnBoardingRoutes.route(serviceLocator: user_di.sl),
        AuthenticationRoutes.shell(
          serviceLocator: user_di.sl,
          rootNavigatorKey: rootNavigatorKey,
          rootNavigatorObserver: rootNavigatorObserver,
        ),
        ApplicationRoutes.shell(
          serviceLocator: user_di.sl,
          rootNavigatorKey: rootNavigatorKey,
          rootNavigatorObserver: rootNavigatorObserver,
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: checkPhoneScreen,
          name: checkPhoneScreen,
          pageBuilder: (context, state) {
            final phone = state.extra as String;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<CheckPhoneCubit>()..sendMessage(phone: phone),
                child: CheckPhoneScreen(phone: phone),
              ),
            );
          },
        ),

      ],
    );
  }
}
