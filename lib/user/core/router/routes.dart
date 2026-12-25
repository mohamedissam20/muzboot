import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/modules/application/core/routes/application_routes.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_routes.dart';
import 'package:shopping/user/modules/on_boarding/core/routes/on_boarding_routes.dart';
import 'package:shopping/user/modules/splash/core/routes/splash_routes.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';
import 'package:shopping/user/features/basic_info/feature.dart'
    show BasicInfoCubit, BasicInfoScreen;
import 'package:shopping/user/features/at_least_one_location/feature.dart'
    show AtLeastOneLocationCubit, AtLeastOneLocationScreen;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

import 'app_navigator_observer.dart';
import 'animations/route_animation_manager.dart';
import 'route_session_reset_manager.dart';
import '../../features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import '../../features/google_maps/presentation/map/screen/map_screen.dart';
import '../../features/google_maps/presentation/search/controller/search_location_cubit.dart';
import '../../features/google_maps/presentation/search/screen/search_location_screen.dart';
import '../../features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';

class Routes {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static const String checkPhoneScreen = RoutePaths.checkPhoneScreen;
  static const String mapScreen = RoutePaths.mapScreen;
  static const String searchPlacesScreen = RoutePaths.searchPlacesScreen;
  static const String homeScreen = ApplicationRoutePaths.homeScreen;
  static const String favouriteScreen = ApplicationRoutePaths.favouriteScreen;
  static const String editProfileScreen =
      ApplicationRoutePaths.editProfileScreen;
  static const String brandsScreen = ApplicationRoutePaths.brandsScreen;
  static const String brandItemsScreen = ApplicationRoutePaths.brandItemsScreen;
  static const String basicInfoScreen = RoutePaths.basicInfoScreen;
  static const String atLeastOneLocationScreen =
      RoutePaths.atLeastOneLocationScreen;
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
          path: basicInfoScreen,
          name: basicInfoScreen,
          pageBuilder: (context, state) {
            final AuthenticationUserEntity authenticationUserEntity =
                state.extra as AuthenticationUserEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext basicInfoContext) => user_di
                    .sl<BasicInfoCubit>(param1: authenticationUserEntity),
                child: BasicInfoScreen(
                  rootNavigatorObserver: rootNavigatorObserver,
                ),
              ),
            );
          },
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: atLeastOneLocationScreen,
          name: atLeastOneLocationScreen,
          pageBuilder: (context, state) {
            final AuthenticationUserEntity authenticationUserEntity =
                state.extra as AuthenticationUserEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext locationContext) =>
                    user_di.sl<AtLeastOneLocationCubit>(
                      param1: authenticationUserEntity,
                    ),
                child: AtLeastOneLocationScreen(
                  rootNavigatorObserver: rootNavigatorObserver,
                ),
              ),
            );
          },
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

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: mapScreen,
          name: mapScreen,
          pageBuilder: (context, state) {
            final Object? extra = state.extra;
            final Map<String, dynamic> map = extra is Map<String, dynamic>
                ? extra
                : const <String, dynamic>{};
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final bool dontUpdateRemotely =
                map['dontUpdateRemotely'] as bool? ?? false;
            final MapSelectionBoundaryEntity? selectionBoundary =
                map['selectionBoundary'] as MapSelectionBoundaryEntity?;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext mapProviderContext) =>
                    user_di.sl<GoogleMapsCubit>(
                      param1: dontUpdateRemotely,
                      param2: selectionBoundary,
                    )..onCameraIdle(initialLocation: initialLocation),
                child: MapScreen(initialLocation: initialLocation),
              ),
            );
          },
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: searchPlacesScreen,
          name: searchPlacesScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: BlocProvider(
                  create: (_) => user_di.sl<SearchLocationCubit>(),
                  child: SearchLocationScreen(),
                ),
              ),
        ),
      ],
    );
  }
}
