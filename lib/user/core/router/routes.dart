import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/router/animations/live_animation_navigation_flags.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/features/authentication/create_account/feature.dart';
import 'package:shopping/user/features/authentication/payment_pin/feature.dart';
import 'package:shopping/user/features/authentication/presentation/presentation.dart'
    as authentication_presentation;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/reset_password/feature.dart'
    as legacy_reset_password;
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
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/splash/feature.dart';
import '../../features/favorite/presentation/controller/favorite_cubit.dart';
import '../../features/home/presentation/controller/home_cubit.dart';
import 'package:shopping/user/features/on_boarding/feature.dart'
    show OnBoardingCubit, OnBoardingScreen;
import 'package:shopping/user/injection_container.dart' as user_di;

import 'app_navigator_observer.dart';
import 'animations/route_animation_manager.dart';
import '../../features/home_layout/controller/home_layout_cubit.dart';
import '../../features/home_layout/screen/home_layout.dart';
import '../../features/authentication/check_email_and_send_verification/presentation/presentation.dart';
import '../../features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import '../../features/google_maps/presentation/map/screen/map_screen.dart';
import '../../features/google_maps/presentation/search/controller/search_location_cubit.dart';
import '../../features/google_maps/presentation/search/screen/search_location_screen.dart';
import '../../features/google_maps/domain/entities/searched_location_entity.dart';
import '../../features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';

GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class Routes {
  static const Duration transitionDuration = RouteAnimationManager.transitionDuration;

  static const String splashScreen = RoutePaths.splashScreen;
  static const String onBoardingScreen = RoutePaths.onBoardingScreen;
  static const String registerScreen = RoutePaths.registerScreen;
  static const String checkMailScreen = RoutePaths.checkMailScreen;
  static const String checkPhoneScreen = RoutePaths.checkPhoneScreen;
  static const String createAccountScreen = RoutePaths.createAccountScreen;
  static const String mapScreen = RoutePaths.mapScreen;
  static const String searchPlacesScreen = RoutePaths.searchPlacesScreen;
  static const String paymentPinScreen = RoutePaths.paymentPinScreen;
  static const String forgetPasswordScreen = RoutePaths.forgetPasswordScreen;
  static const String verifyOtpScreen = RoutePaths.verifyOtpScreen;
  static const String resetPasswordScreen = RoutePaths.resetPasswordScreen;
  static const String homeScreen = RoutePaths.homeScreen;
  static const String favouriteScreen = RoutePaths.favouriteScreen;
  static const String editProfileScreen = RoutePaths.editProfileScreen;
  static const String brandsScreen = RoutePaths.brandsScreen;
  static const String brandItemsScreen = RoutePaths.brandItemsScreen;
  static const String rememberMeScreen = RoutePaths.rememberMeScreen;
  static const String cartScreen = RoutePaths.cartScreen;
  static const String chatScreen = RoutePaths.chatScreen;
  static const String chatDetailsScreen = RoutePaths.chatDetailsScreen;

  static final ValueNotifier<int> session = ValueNotifier<int>(0);

  static String nextInitialLocation = splashScreen;
  static Object? nextInitialExtra;

  static void resetTo(String location, {Object? extra, String? comingFrom}) {
    LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.prepareForStartingAnimation();
    navTracker.fromPath = comingFrom;
    navTracker.toPath = location;
    nextInitialLocation = location;
    nextInitialExtra = extra;
    session.value++;
  }

  static int? _cachedSessionId;
  static GoRouter? _cachedRouter;

  static GoRouter createRouter(int sessionId) {
    if (_cachedRouter != null && _cachedSessionId == sessionId) {
      return _cachedRouter!;
    }

    _cachedRouter?.dispose();
    _cachedRouter = null;
    _cachedSessionId = sessionId;

    final initialLoc = nextInitialLocation;
    final initialEx = nextInitialExtra;
    nextInitialExtra = null;

    final homeBranchKey = GlobalKey<NavigatorState>();
    final favBranchKey = GlobalKey<NavigatorState>();
    final conversationsBranchKey = GlobalKey<NavigatorState>();

    final homeObserver = AppNavigatorObserver();
    final favoriteObserver = AppNavigatorObserver();
    final conversationsObserver = AppNavigatorObserver();

    _cachedRouter = GoRouter(
      initialLocation: initialLoc,
      initialExtra: initialEx,
      navigatorKey: rootNavigatorKey,
      observers: [rootObserver],
      routes: [
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: splashScreen,
          name: splashScreen,
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (splashContext) => user_di.sl<SplashCubit>()..gettingData(),
              child: SplashScreen(
                onNavigate: (BuildContext navigationContext, SplashResolutionEntity resolution) {
                  switch (resolution.destination) {
                    case SplashDestination.onBoarding:
                      navigationContext.go(onBoardingScreen);
                      break;
                    case SplashDestination.register:
                      navigationContext.go(registerScreen);
                      break;
                    case SplashDestination.rememberMe:
                      navigationContext.go(rememberMeScreen);
                      break;
                    case SplashDestination.home:
                      navigationContext.go(homeScreen);
                      break;
                  }
                },
              ),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: onBoardingScreen,
          name: onBoardingScreen,
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext onBoardingContext) =>
                  user_di.sl<OnBoardingCubit>(),
              child: const OnBoardingScreen(),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: rememberMeScreen,
          name: rememberMeScreen,
          pageBuilder: (context, state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: BlocProvider(
                  create: (BuildContext providerContext) =>
                      user_di.sl<
                        authentication_presentation.RememberMeCubit
                      >()..loadSavedAccount(),
                  child: const authentication_presentation.RememberMeScreen(),
                ),
              ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: registerScreen,
          name: registerScreen,
          pageBuilder: (context, state) {
            final bool? guestMode = state.extra as bool?;
            if (guestMode == true) LiveAnimationNavigationFlagsManager.isTapingOnJoinUsToStartRegisterSlideUpAnimation.prepareForStartingAnimation();
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<authentication_presentation.RegisterCubit>(),
                child: authentication_presentation.RegisterScreen(
                  guestMode: guestMode,
                ),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: checkMailScreen,
          name: checkMailScreen,
          pageBuilder: (context, state) {
            final model = state.extra as EmailParametersModel;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<CheckMailCubit>()..sendMessage(email: model.email),
                child: CheckMailScreen(emailParametersModel: model),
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
                create: (_) => user_di.sl<CheckPhoneCubit>()..sendMessage(phone: phone),
                child: CheckPhoneScreen(phone: phone),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: createAccountScreen,
          name: createAccountScreen,
          pageBuilder: (context, state) {
            final email = state.extra as String;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<CreateAccountCubit>(),
                child: CreateAccountScreen(
                  email: email,
                  onSelectLocation: (mapContext) async {
                    final result = await mapContext.push(Routes.mapScreen, extra: {'initialLocation': null, 'dontUpdateRemotely': true});
                    if (result is LocationLatLngAndDisplayNameEntity) {
                      return CreateAccountLocationEntity(latitude: result.lat, longitude: result.lon, displayName: result.displayName);
                    }
                    return null;
                  },
                  onSuccess: (userDataEntity) => Routes.resetTo(Routes.paymentPinScreen, comingFrom: Routes.createAccountScreen, extra: userDataEntity),
                ),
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
                create: (BuildContext mapProviderContext) => user_di
                    .sl<GoogleMapsCubit>(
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
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(create: (_) => user_di.sl<SearchLocationCubit>(), child: SearchLocationScreen()),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: paymentPinScreen,
          name: paymentPinScreen,
          pageBuilder: (context, state) {
            final UserDataEntity user = state.extra as UserDataEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext context) => user_di.sl<PaymentPinCubit>(),
                child: PaymentPinScreen(userDataEntity: user),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: forgetPasswordScreen,
          name: forgetPasswordScreen,
          pageBuilder: (context, state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (_) =>
                  user_di.sl<authentication_presentation.ForgetPasswordCubit>(),
              child: const authentication_presentation.ForgetPasswordScreen(),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: verifyOtpScreen,
          name: verifyOtpScreen,
          pageBuilder: (context, state) {
            final authentication_presentation.VerifyOtpScreenParameters
                parameters =
                state.extra
                    as authentication_presentation.VerifyOtpScreenParameters;

            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<
                  authentication_presentation.VerifyOtpCubit
                >(
                  param1: parameters.flow,
                  param2: parameters.email,
                ),
                child: authentication_presentation.VerifyOtpScreen(
                  email: parameters.email,
                  flow: parameters.flow,
                ),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: resetPasswordScreen,
          name: resetPasswordScreen,
          pageBuilder: (context, state) {
            final Object? extra = state.extra;
            if (extra
                is authentication_presentation.ResetPasswordScreenParameters) {
              return RouteAnimationManager.buildTransitionPage(
                state: state,
                child: BlocProvider(
                  create: (BuildContext providerContext) => user_di.sl<
                    authentication_presentation.ResetPasswordCubit
                  >(param1: extra.accessToken),
                  child: authentication_presentation.ResetPasswordScreen(
                    email: extra.email,
                  ),
                ),
              );
            }

            final String email = extra as String;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext providerContext) => user_di
                    .sl<legacy_reset_password.ResetPasswordCubit>()
                  ..sendResetPasswordMessage(email: email),
                child: legacy_reset_password.ResetPasswordScreen(email: email),
              ),
            );
          },
        ),
        StatefulShellRoute.indexedStack(
          parentNavigatorKey: rootNavigatorKey,
          notifyRootObserver: true,
          pageBuilder: (context, state, navigationShell) {
            final UserDataEntity? user = state.extra as UserDataEntity?;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<HomeLayoutCubit>()..retry(userData: user),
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

    return _cachedRouter!;
  }
}
