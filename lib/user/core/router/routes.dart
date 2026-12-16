import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_routes.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/features/basic_info/feature.dart' show BasicInfoCubit, BasicInfoScreen;
import 'package:shopping/user/features/at_least_one_location/feature.dart' show AtLeastOneLocationCubit, AtLeastOneLocationScreen;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_cubit.dart';
import 'package:shopping/user/features/brands/presentation/screen/user_brands_screen.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';
import 'package:shopping/user/features/cart/presentation/screen/cart_screen.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_parameters.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/screen/chat_screen.dart';
import 'package:shopping/user/features/conversations/presentation/screen/conversations_screen.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/features/favorite/presentation/screen/favorites_screen.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/features/home/presentation/screen/home_screen.dart';

import '../../features/favorite/presentation/controller/favorite_cubit.dart';
import '../../features/home/presentation/controller/home_cubit.dart';

import 'package:shopping/user/features/on_boarding/feature.dart' show OnBoardingCubit, OnBoardingScreen;
import 'package:shopping/user/injection_container.dart' as user_di;

import '../utils/app_constants.dart';
import '../utils/dialog.dart';
import 'app_navigator_observer.dart';
import 'animations/route_animation_manager.dart';
import 'route_session_reset_manager.dart';
import '../../features/home_layout/controller/home_layout_cubit.dart';
import '../../features/home_layout/screen/home_layout.dart';
import '../../features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import '../../features/google_maps/presentation/map/screen/map_screen.dart';
import '../../features/google_maps/presentation/search/controller/search_location_cubit.dart';
import '../../features/google_maps/presentation/search/screen/search_location_screen.dart';
import '../../features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';

class Routes {
  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
  static Future<String?>? activeInvalidRouteRedirect;

  static const String onBoardingScreen = RoutePaths.onBoardingScreen;
  static const String checkPhoneScreen = RoutePaths.checkPhoneScreen;
  static const String mapScreen = RoutePaths.mapScreen;
  static const String searchPlacesScreen = RoutePaths.searchPlacesScreen;
  static const String homeScreen = RoutePaths.homeScreen;
  static const String favouriteScreen = RoutePaths.favouriteScreen;
  static const String editProfileScreen = RoutePaths.editProfileScreen;
  static const String brandsScreen = RoutePaths.brandsScreen;
  static const String brandItemsScreen = RoutePaths.brandItemsScreen;
  static const String basicInfoScreen = RoutePaths.basicInfoScreen;
  static const String atLeastOneLocationScreen = RoutePaths.atLeastOneLocationScreen;
  static const String cartScreen = RoutePaths.cartScreen;
  static const String chatScreen = RoutePaths.chatScreen;
  static const String chatDetailsScreen = RoutePaths.chatDetailsScreen;

  static GoRouter createRouter() {
    return RouteSessionResetManager.createRouter(buildRouter: buildRouterForSession);
  }

  static Future<String?> redirectToRegisterAfterInvalidRouteExtra({
    required BuildContext context,
  }) async {
    final Future<String?>? currentRedirect = activeInvalidRouteRedirect;
    if (currentRedirect != null) return currentRedirect;

    final Future<String?> redirect =
        showInvalidRouteExtraDialogAndLogout(context: context);
    activeInvalidRouteRedirect = redirect;

    try {
      return await redirect;
    } finally {
      if (identical(activeInvalidRouteRedirect, redirect)) {
        activeInvalidRouteRedirect = null;
      }
    }
  }

  static Future<String?> showInvalidRouteExtraDialogAndLogout({
    required BuildContext context,
  }) async {
    if (!context.mounted) return AuthenticationRoutePaths.registerScreen;

    await showAppJustOkDialog(
      context: context,
      title: 'Session information unavailable',
      content:
          'We could not verify the account information required to open this page. Please sign in again to continue.',
      okText: 'Continue',
      type: DialogType.error,
    );

    final String? logoutRoute = await AppConstants.appCubit.logout();
    if (logoutRoute != null) {
      RouteSessionResetManager.resetTo(AuthenticationRoutePaths.registerScreen);
    }

    return AuthenticationRoutePaths.registerScreen;
  }

  static GoRouter buildRouterForSession(String initialLoc, Object? initialEx) {
    final homeBranchKey = GlobalKey<NavigatorState>();
    final favBranchKey = GlobalKey<NavigatorState>();
    final conversationsBranchKey = GlobalKey<NavigatorState>();

    final AppNavigatorObserver rootNavigatorObserver = AppNavigatorObserver();

    final homeObserver = AppNavigatorObserver();
    final favoriteObserver = AppNavigatorObserver();
    final conversationsObserver = AppNavigatorObserver();

    return GoRouter(
      initialLocation: initialLoc,
      initialExtra: initialEx,
      navigatorKey: rootNavigatorKey,
      observers: [rootNavigatorObserver],
      routes: [
        AuthenticationRoutes.shell(
          serviceLocator: user_di.sl,
          rootNavigatorKey: rootNavigatorKey,
          rootNavigatorObserver: rootNavigatorObserver,
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: basicInfoScreen,
          name: basicInfoScreen,
          redirect: (BuildContext context, GoRouterState state) async {
            if (state.extra is AuthenticationUserEntity) return null;
            return redirectToRegisterAfterInvalidRouteExtra(context: context);
          },
          pageBuilder: (context, state) {
            final AuthenticationUserEntity authenticationUserEntity = state.extra as AuthenticationUserEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext basicInfoContext) => user_di.sl<BasicInfoCubit>(param1: authenticationUserEntity),
                child: const BasicInfoScreen(),
              ),
            );
          },
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: atLeastOneLocationScreen,
          name: atLeastOneLocationScreen,
          redirect: (BuildContext context, GoRouterState state) async {
            if (state.extra is AuthenticationUserEntity) return null;
            return redirectToRegisterAfterInvalidRouteExtra(context: context);
          },
          pageBuilder: (context, state) {
            final AuthenticationUserEntity authenticationUserEntity = state.extra as AuthenticationUserEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext locationContext) => user_di.sl<AtLeastOneLocationCubit>(param1: authenticationUserEntity),
                child: const AtLeastOneLocationScreen(),
              ),
            );
          },
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: onBoardingScreen,
          name: onBoardingScreen,
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(create: (BuildContext onBoardingContext) => user_di.sl<OnBoardingCubit>(), child: const OnBoardingScreen()),
          ),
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
                create: (_) => user_di.sl<CheckPhoneCubit>()..sendMessage(phone: phone),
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
            final Map<String, dynamic> map = extra is Map<String, dynamic> ? extra : const <String, dynamic>{};
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final bool dontUpdateRemotely = map['dontUpdateRemotely'] as bool? ?? false;
            final MapSelectionBoundaryEntity? selectionBoundary = map['selectionBoundary'] as MapSelectionBoundaryEntity?;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext mapProviderContext) => user_di.sl<GoogleMapsCubit>(param1: dontUpdateRemotely, param2: selectionBoundary)..onCameraIdle(initialLocation: initialLocation),
                child: MapScreen(initialLocation: initialLocation),
              ),
            );
          },
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: searchPlacesScreen,
          name: searchPlacesScreen,
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(create: (_) => user_di.sl<SearchLocationCubit>(), child: SearchLocationScreen()),
          ),
        ),

        StatefulShellRoute.indexedStack(
          parentNavigatorKey: rootNavigatorKey,
          notifyRootObserver: true,
          redirect: (BuildContext context, GoRouterState state) async {
            if (state.extra == true || state.extra is AuthenticationUserEntity) {
              return null;
            }
            return redirectToRegisterAfterInvalidRouteExtra(context: context);
          },
          pageBuilder: (context, state, navigationShell) {
            final Object? extra = state.extra;
            final AuthenticationUserEntity? authenticationUserEntity = extra is AuthenticationUserEntity ? extra : null;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<HomeLayoutCubit>(param1: authenticationUserEntity),
                child: HomeLayout(navigationShell: navigationShell),
              ),
            );
          },
          branches: [
            StatefulShellBranch(
              navigatorKey: homeBranchKey,
              observers: [homeObserver],
              routes: [
                GoRoute(
                  path: homeScreen,
                  name: homeScreen,
                  pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
                    state: state,
                    child: BlocProvider(create: (_) => user_di.sl<HomeCubit>()..getHomeScreenData(), child: HomeScreen()),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: favBranchKey,
              observers: [favoriteObserver],
              routes: [
                GoRoute(
                  path: favouriteScreen,
                  name: favouriteScreen,
                  pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
                    state: state,
                    child: BlocProvider(create: (_) => user_di.sl<FavoriteCubit>()..getLikedItems(), child: FavoritesScreen()),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: conversationsBranchKey,
              observers: [conversationsObserver],
              routes: [
                GoRoute(
                  path: chatScreen,
                  name: chatScreen,
                  pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
                    state: state,
                    child: BlocProvider(create: (_) => user_di.sl<ConversationsCubit>()..start(), child: const ConversationsScreen()),
                  ),
                ),
              ],
            ),
          ],
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: editProfileScreen,
          name: editProfileScreen,
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(create: (_) => user_di.sl<EditProfileCubit>()..start(), child: EditProfileScreen()),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: brandsScreen,
          name: brandsScreen,
          pageBuilder: (context, state) {
            final partitionEntity = state.extra as PartitionEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<BrandsCubit>()..getBrands(partitionEntity: partitionEntity),
                child: UserBrandsScreen(partitionEntity: partitionEntity),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: brandItemsScreen,
          name: brandItemsScreen,
          pageBuilder: (context, state) {
            final entity = state.extra as ItemsScreenParametersEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<BrandItemsCubit>()..getCategories(partitionId: entity.partitionId, brandEntity: entity.brandEntity),
                child: BrandItemsScreen(itemsScreenParametersEntity: entity),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: cartScreen,
          name: cartScreen,
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(create: (_) => user_di.sl<CartCubit>()..start(), child: CartScreen()),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: chatDetailsScreen,
          name: chatDetailsScreen,
          pageBuilder: (context, state) {
            final params = state.extra is ChatParameters ? state.extra as ChatParameters : ChatParameters(conversationId: state.uri.queryParameters['id'] ?? '');
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<ChatCubit>(param1: params)..start(),
                child: const ChatScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}
