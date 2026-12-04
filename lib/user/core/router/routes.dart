import 'dart:async';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/features/user_profile/presentation/presentation.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/presentation.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/screen/supabase_home_screen.dart';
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
import '../../features/on_boarding/on_boarding_screen.dart';

import 'package:shopping/user/injection_container.dart' as user_di;

import 'app_navigator_observer.dart';
import 'animations/route_animation_manager.dart';
import '../../features/home_layout/controller/home_layout_cubit.dart';
import '../../features/home_layout/screen/home_layout.dart';
import '../../features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import '../../features/google_maps/presentation/map/screen/map_screen.dart';
import '../../features/google_maps/presentation/search/controller/search_location_cubit.dart';
import '../../features/google_maps/presentation/search/screen/search_location_screen.dart';
import '../../features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';

class AuthRouterRefreshListenable extends ChangeNotifier {
  final AccountAccessCubit accountAccessCubit;
  late final StreamSubscription<AccountAccessState> subscription;
  bool isStartupSplashComplete = false;
  bool isGuestMode = false;
  late AccountAccessStatus previousAccountAccessStatus;

  AuthRouterRefreshListenable({required this.accountAccessCubit}) {
    previousAccountAccessStatus = accountAccessCubit.state.status;
    subscription = accountAccessCubit.stream.listen(handleAccountAccessState);
  }

  void handleAccountAccessState(AccountAccessState state) {
    if ((previousAccountAccessStatus == AccountAccessStatus.ready ||
            previousAccountAccessStatus ==
                AccountAccessStatus.profileRequired) &&
        state.status == AccountAccessStatus.signedOut) {
      RouteAnimationManager.prepareLogoutTransition();
    }
    if (state.status == AccountAccessStatus.ready ||
        state.status == AccountAccessStatus.profileRequired) {
      isGuestMode = false;
    }
    previousAccountAccessStatus = state.status;
    notifyListeners();
  }

  void completeStartupSplash() {
    if (isStartupSplashComplete) return;
    isStartupSplashComplete = true;
    notifyListeners();
  }

  void enterGuestMode() {
    isGuestMode = true;
    notifyListeners();
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }
}

GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class Routes {
  static const Duration transitionDuration =
      RouteAnimationManager.transitionDuration;

  static const String startupScreen = RoutePaths.startupScreen;
  static const String authenticationScreen = RoutePaths.authenticationScreen;
  static const String verificationScreen = RoutePaths.verificationScreen;
  static const String profileSetupScreen = RoutePaths.profileSetupScreen;
  static const String profileMapScreen = RoutePaths.profileMapScreen;
  static const String accountHomeScreen = RoutePaths.accountHomeScreen;
  static const String onBoardingScreen = RoutePaths.onBoardingScreen;
  static const String checkPhoneScreen = RoutePaths.checkPhoneScreen;
  static const String mapScreen = RoutePaths.mapScreen;
  static const String searchPlacesScreen = RoutePaths.searchPlacesScreen;
  static const String homeScreen = RoutePaths.homeScreen;
  static const String favouriteScreen = RoutePaths.favouriteScreen;
  static const String editProfileScreen = RoutePaths.editProfileScreen;
  static const String brandsScreen = RoutePaths.brandsScreen;
  static const String brandItemsScreen = RoutePaths.brandItemsScreen;
  static const String cartScreen = RoutePaths.cartScreen;
  static const String chatScreen = RoutePaths.chatScreen;
  static const String chatDetailsScreen = RoutePaths.chatDetailsScreen;

  static final ValueNotifier<int> session = ValueNotifier<int>(0);

  static String nextInitialLocation = startupScreen;
  static Object? nextInitialExtra;

  static void resetTo(String location, {Object? extra, String? comingFrom}) {
    RouteAnimationManager.prepareLogoutTransition();
    navTracker.fromPath = comingFrom;
    navTracker.toPath = location;
    nextInitialLocation = location;
    nextInitialExtra = extra;
    session.value++;
  }

  static void continueAsGuest({
    required BuildContext context,
    required AuthRouterRefreshListenable refreshListenable,
  }) {
    refreshListenable.enterGuestMode();
    RouteAnimationManager.prepareContinueAsGuestTransition();
    context.go(homeScreen);
  }

  static void openAuthenticationFromGuest(BuildContext context) {
    unawaited(context.push<void>(authenticationScreen, extra: true));
  }

  static int? _cachedSessionId;
  static GoRouter? _cachedRouter;

  static GoRouter createRouter(
    int sessionId, {
    required AccountAccessCubit accountAccessCubit,
    required AuthRouterRefreshListenable refreshListenable,
  }) {
    if (_cachedRouter != null && _cachedSessionId == sessionId) {
      return _cachedRouter!;
    }

    _cachedRouter?.dispose();
    _cachedRouter = null;
    _cachedSessionId = sessionId;

    final String initialLoc = nextInitialLocation;
    final Object? initialEx = nextInitialExtra;
    nextInitialExtra = null;

    final GlobalKey<NavigatorState> homeBranchKey = GlobalKey<NavigatorState>();
    final GlobalKey<NavigatorState> favBranchKey = GlobalKey<NavigatorState>();
    final GlobalKey<NavigatorState> conversationsBranchKey =
        GlobalKey<NavigatorState>();

    final AppNavigatorObserver homeObserver = AppNavigatorObserver();
    final AppNavigatorObserver favoriteObserver = AppNavigatorObserver();
    final AppNavigatorObserver conversationsObserver = AppNavigatorObserver();

    _cachedRouter = GoRouter(
      initialLocation: initialLoc,
      initialExtra: initialEx,
      navigatorKey: rootNavigatorKey,
      observers: [rootObserver],
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) {
        final AccountAccessState accessState = accountAccessCubit.state;
        final String location = state.matchedLocation;
        final bool isStartup = location == startupScreen;
        final bool isAuthentication = location == authenticationScreen;
        final bool isVerification = location == verificationScreen;
        final bool isProfileSetup = location == profileSetupScreen;
        final bool isProfileLocation =
            location == profileMapScreen || location == searchPlacesScreen;
        final bool isOnboarding = location == onBoardingScreen;

        if (!refreshListenable.isStartupSplashComplete) {
          return isStartup ? null : startupScreen;
        }

        if (accessState.status == AccountAccessStatus.signedOut &&
            refreshListenable.isGuestMode) {
          if (isStartup) return homeScreen;
          if (isVerification ||
              isProfileSetup ||
              location == profileMapScreen ||
              location == accountHomeScreen) {
            return authenticationScreen;
          }
          return null;
        }

        if (accessState.status == AccountAccessStatus.initial ||
            accessState.status == AccountAccessStatus.restoring) {
          return isStartup ? null : startupScreen;
        }
        if (accessState.status == AccountAccessStatus.startupFailure ||
            accessState.status == AccountAccessStatus.signedOut) {
          return isAuthentication || isOnboarding ? null : authenticationScreen;
        }
        if (accessState.status == AccountAccessStatus.verificationRequired) {
          return isVerification ? null : verificationScreen;
        }
        if (accessState.status == AccountAccessStatus.profileRequired) {
          return isProfileSetup || isProfileLocation
              ? null
              : profileSetupScreen;
        }
        if (accessState.status == AccountAccessStatus.ready) {
          return isStartup ||
                  isAuthentication ||
                  isVerification ||
                  isProfileSetup
              ? accountHomeScreen
              : null;
        }
        if (accessState.status == AccountAccessStatus.failure) {
          if (accessState.challenge != null) {
            return isVerification ? null : verificationScreen;
          }
          return isStartup ? authenticationScreen : null;
        }
        if (accessState.status == AccountAccessStatus.oauthWaiting) {
          return isAuthentication ? null : authenticationScreen;
        }
        if (accessState.status == AccountAccessStatus.working) {
          if (accessState.challenge != null) {
            return isVerification ? null : verificationScreen;
          }
          return isStartup || isAuthentication ? null : authenticationScreen;
        }
        return authenticationScreen;
      },
      routes: [
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: startupScreen,
          name: startupScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: SplashScreen(
                  splashVideoPlayer: user_di
                      .sl<AccountAccessSplashVideoPlayer>(),
                  onSplashCompleted: refreshListenable.completeStartupSplash,
                ),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: authenticationScreen,
          name: authenticationScreen,
          pageBuilder: (context, state) {
            final bool isGuestEntry = state.extra == true;
            if (isGuestEntry) {
              RouteAnimationManager.prepareJoinUsTransition();
            }
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: AccountAccessScreen(
                guestMode: isGuestEntry || refreshListenable.isGuestMode,
                onContinueAsGuest: () => Routes.continueAsGuest(
                  context: context,
                  refreshListenable: refreshListenable,
                ),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: verificationScreen,
          name: verificationScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: const VerificationScreen(),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: profileSetupScreen,
          name: profileSetupScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: BlocProvider<ProfileSetupCubit>(
                  create: (_) => user_di.sl<ProfileSetupCubit>(),
                  child: const ProfileSetupScreen(),
                ),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: accountHomeScreen,
          name: accountHomeScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: const SupabaseHomeScreen(),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: onBoardingScreen,
          name: onBoardingScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: OnBoardingScreen(),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: checkPhoneScreen,
          name: checkPhoneScreen,
          pageBuilder: (context, state) {
            final String phone = state.extra as String;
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
          path: profileMapScreen,
          name: profileMapScreen,
          pageBuilder: (context, state) {
            final Object? extra = state.extra;
            final Map<String, dynamic> map = extra is Map<String, dynamic>
                ? extra
                : const <String, dynamic>{};
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final MapSelectionBoundaryEntity? selectionBoundary =
                map['selectionBoundary'] as MapSelectionBoundaryEntity?;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<GoogleMapsCubit>(
                  param1: true,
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
        StatefulShellRoute.indexedStack(
          parentNavigatorKey: rootNavigatorKey,
          notifyRootObserver: true,
          pageBuilder: (context, state, navigationShell) {
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<HomeLayoutCubit>()..retry(profile: null),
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
                  pageBuilder: (context, state) =>
                      RouteAnimationManager.buildTransitionPage(
                        state: state,
                        child: BlocProvider(
                          create: (_) =>
                              user_di.sl<HomeCubit>()..getHomeScreenData(),
                          child: HomeScreen(),
                        ),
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
                  pageBuilder: (context, state) =>
                      RouteAnimationManager.buildTransitionPage(
                        state: state,
                        child: BlocProvider(
                          create: (_) =>
                              user_di.sl<FavoriteCubit>()..getLikedItems(),
                          child: FavoritesScreen(),
                        ),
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
                  pageBuilder: (context, state) =>
                      RouteAnimationManager.buildTransitionPage(
                        state: state,
                        child: BlocProvider(
                          create: (_) =>
                              user_di.sl<ConversationsCubit>()..start(),
                          child: const ConversationsScreen(),
                        ),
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
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: BlocProvider(
                  create: (_) => user_di.sl<EditProfileCubit>()..start(),
                  child: EditProfileScreen(),
                ),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: brandsScreen,
          name: brandsScreen,
          pageBuilder: (context, state) {
            final PartitionEntity partitionEntity =
                state.extra as PartitionEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<BrandsCubit>()
                      ..getBrands(partitionEntity: partitionEntity),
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
            final ItemsScreenParametersEntity entity =
                state.extra as ItemsScreenParametersEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<BrandItemsCubit>()
                  ..getCategories(
                    partitionId: entity.partitionId,
                    brandEntity: entity.brandEntity,
                  ),
                child: BrandItemsScreen(itemsScreenParametersEntity: entity),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: cartScreen,
          name: cartScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: BlocProvider(
                  create: (_) => user_di.sl<CartCubit>()..start(),
                  child: CartScreen(),
                ),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: chatDetailsScreen,
          name: chatDetailsScreen,
          pageBuilder: (context, state) {
            final ChatParameters params = state.extra is ChatParameters
                ? state.extra as ChatParameters
                : ChatParameters(
                    conversationId: state.uri.queryParameters['id'] ?? '',
                  );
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

    return _cachedRouter!;
  }

  static void disposeRouter() {
    _cachedRouter?.dispose();
    _cachedRouter = null;
    _cachedSessionId = null;
  }
}
