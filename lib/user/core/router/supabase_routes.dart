import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/features/user_profile/presentation/presentation.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/presentation.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/screen/supabase_home_screen.dart';
import 'package:shopping/user/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/user/features/google_maps/presentation/map/screen/map_screen.dart';
import 'package:shopping/user/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/user/features/google_maps/presentation/search/screen/search_location_screen.dart';
import 'package:shopping/user/features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

class SupabaseRoutePaths {
  static const String startup = '/startup';
  static const String authentication = '/auth';
  static const String verification = '/verification';
  static const String profileSetup = '/profile';
  static const String profileMap = '/profile/map';
  static const String home = '/home';
  static const String placeSearch = RoutePaths.searchPlacesScreen;
}

class SupabaseRouterRefreshListenable extends ChangeNotifier {
  final AccountAccessCubit accountAccessCubit;
  late final StreamSubscription<AccountAccessStates> subscription;

  SupabaseRouterRefreshListenable({required this.accountAccessCubit}) {
    subscription = accountAccessCubit.stream.listen((
      AccountAccessStates state,
    ) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }
}

class SupabaseRoutes {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter createRouter({
    required AccountAccessCubit accountAccessCubit,
    required SupabaseRouterRefreshListenable refreshListenable,
  }) {
    return GoRouter(
      initialLocation: SupabaseRoutePaths.startup,
      navigatorKey: rootNavigatorKey,
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) {
        final AccountAccessStates accessState = accountAccessCubit.state;
        final String location = state.matchedLocation;
        final bool isStartup = location == SupabaseRoutePaths.startup;
        final bool isAuthentication =
            location == SupabaseRoutePaths.authentication;
        final bool isVerification = location == SupabaseRoutePaths.verification;
        final bool isProfileSetup = location == SupabaseRoutePaths.profileSetup;
        final bool isMapRoute =
            location == SupabaseRoutePaths.profileMap ||
            location == SupabaseRoutePaths.placeSearch;
        final bool isHome = location == SupabaseRoutePaths.home;

        if (accessState is AccountAccessInitial ||
            accessState is AccountAccessRestoring) {
          return isStartup ? null : SupabaseRoutePaths.startup;
        }
        if (accessState is AccountAccessStartupFailure ||
            accessState is AccountAccessSignedOut) {
          return isAuthentication ? null : SupabaseRoutePaths.authentication;
        }
        if (accessState is AccountAccessVerificationRequired) {
          return isVerification ? null : SupabaseRoutePaths.verification;
        }
        if (accessState is AccountAccessProfileRequired) {
          return isProfileSetup || isMapRoute
              ? null
              : SupabaseRoutePaths.profileSetup;
        }
        if (accessState is AccountAccessReady) {
          return isHome || isMapRoute ? null : SupabaseRoutePaths.home;
        }
        if (accessState is AccountAccessFailure) {
          if (accessState.challenge != null) {
            return isVerification ? null : SupabaseRoutePaths.verification;
          }
          if (isStartup) return SupabaseRoutePaths.authentication;
          return null;
        }
        if (accessState is AccountAccessOAuthWaiting) {
          return isAuthentication ? null : SupabaseRoutePaths.authentication;
        }
        if (accessState is AccountAccessWorking) {
          if (accessState.challenge != null) {
            return isVerification ? null : SupabaseRoutePaths.verification;
          }
          if (isStartup || isAuthentication || isHome) return null;
          return SupabaseRoutePaths.authentication;
        }
        return SupabaseRoutePaths.authentication;
      },
      routes: [
        GoRoute(
          path: SupabaseRoutePaths.startup,
          builder: (BuildContext context, GoRouterState state) =>
              const AuthGateScreen(),
        ),
        GoRoute(
          path: SupabaseRoutePaths.authentication,
          builder: (BuildContext context, GoRouterState state) =>
              const AccountAccessScreen(),
        ),
        GoRoute(
          path: SupabaseRoutePaths.verification,
          builder: (BuildContext context, GoRouterState state) =>
              const VerificationScreen(),
        ),
        GoRoute(
          path: SupabaseRoutePaths.profileSetup,
          builder: (BuildContext context, GoRouterState state) =>
              BlocProvider<ProfileSetupCubit>(
                create: (BuildContext context) =>
                    user_di.sl<ProfileSetupCubit>(),
                child: const ProfileSetupScreen(),
              ),
        ),
        GoRoute(
          path: SupabaseRoutePaths.profileMap,
          builder: (BuildContext context, GoRouterState state) {
            final Object? extra = state.extra;
            final Map<String, dynamic> map = extra is Map<String, dynamic>
                ? extra
                : const <String, dynamic>{};
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final bool dontUpdateRemotely =
                map['dontUpdateRemotely'] as bool? ?? true;
            final MapSelectionBoundaryEntity? selectionBoundary =
                map['selectionBoundary'] as MapSelectionBoundaryEntity?;
            return BlocProvider<GoogleMapsCubit>(
              create: (BuildContext context) => user_di.sl<GoogleMapsCubit>(
                param1: dontUpdateRemotely,
                param2: selectionBoundary,
              )..onCameraIdle(initialLocation: initialLocation),
              child: MapScreen(initialLocation: initialLocation),
            );
          },
        ),
        GoRoute(
          path: SupabaseRoutePaths.placeSearch,
          builder: (BuildContext context, GoRouterState state) =>
              BlocProvider<SearchLocationCubit>(
                create: (BuildContext context) =>
                    user_di.sl<SearchLocationCubit>(),
                child: SearchLocationScreen(),
              ),
        ),
        GoRoute(
          path: SupabaseRoutePaths.home,
          builder: (BuildContext context, GoRouterState state) =>
              const SupabaseHomeScreen(),
        ),
      ],
    );
  }
}
