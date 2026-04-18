import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/create_account_screen.dart';
import 'package:shopping/user/features/authentication/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/authentication/forget_password/screen/forget_password_screen.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/screen/payment_pin_screen.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/features/authentication/remind_me/presentation/controller/remind_me_cubit.dart';
import 'package:shopping/user/features/authentication/remind_me/presentation/screen/remind_me_screen.dart';
import 'package:shopping/user/features/authentication/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/features/authentication/reset_password/screen/reset_password_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_cubit.dart';
import 'package:shopping/user/features/brands/presentation/screen/user_brands_screen.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';
import 'package:shopping/user/features/cart/presentation/screen/cart_screen.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/features/favorite/presentation/screen/favorites_screen.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/features/home/presentation/screen/home_screen.dart';
import 'package:shopping/user/features/splash/controller/splash_cubit.dart';
import 'package:shopping/user/features/splash/screen/splash_screen.dart';
import '../../features/brand_items/domain/entities/items_screen_parameters_entity.dart';
import '../../features/favorite/presentation/controller/favorite_cubit.dart';
import '../../features/home/presentation/controller/home_cubit.dart';
import '../../features/on_boarding/on_boarding_screen.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

import '../../features/home_layout/controller/home_layout_cubit.dart';
import '../../features/home_layout/screen/home_layout.dart';
import '../features/email_check_and_send_verification/presentation/check_email/controller/check_email_cubit.dart';
import '../features/email_check_and_send_verification/presentation/check_email/screen/check_mail_screen.dart';
import '../features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import '../features/google_maps/presentation/map/screen/map_screen.dart';
import '../features/google_maps/presentation/search/controller/search_location_cubit.dart';
import '../features/google_maps/presentation/search/screen/search_location_screen.dart';
import '../features/phone_check_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../features/phone_check_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';

GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class Routes {
  static const Duration transitionDuration = Duration(milliseconds: 300);
  static const String splashScreen = "/splashScreen";
  static const String onBoardingScreen = "/onBoardingScreen";
  static const String registerScreen = "/registerScreen";
  static const String checkMailScreen = "/checkMailScreen";
  static const String checkPhoneScreen = "/checkPhoneScreen";
  static const String createAccountScreen = "/createAccountScreen";
  static const String mapScreen = "/mapScreen";
  static const String searchPlacesScreen = "/searchPlacesScreen";
  static const String paymentPinScreen = "/paymentPinScreen";
  static const String forgetPasswordScreen = "/forgetPasswordScreen";
  static const String resetPasswordScreen = "/resetPasswordScreen";
  static const String homeScreen = "/homeScreen";
  static const String favouriteScreen = "/favouriteScreen";
  static const String editProfileScreen = "/editProfileScreen";
  static const String brandsScreen = "/brandsScreen";
  static const String brandItemsScreen = "/brandItemsScreen";
  static const String remindMeScreen = "/remindMeScreen";
  static const String cartScreen = "/cartScreen";

  static final ValueNotifier<int> session = ValueNotifier<int>(0);

  static String nextInitialLocation = splashScreen;
  static Object? nextInitialExtra;

  static void resetTo(String location, {Object? extra}) {
    nextInitialLocation = location;
    nextInitialExtra = extra;
    session.value++;
  }

  static int? _cachedSessionId;
  static GoRouter? _cachedRouter;

  static CustomTransitionPage _page({
    required GoRouterState state,
    required Widget child,
    Offset? slideInBeginOffset,
    Offset? slideOutEndOffset,
    bool hasSlideIn = true,
  }) {
    return CustomTransitionPage(
      name: state.matchedLocation,
      key: state.pageKey,
      fullscreenDialog: false,
      transitionDuration: const Duration(milliseconds: 300),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final slideOut =
            Tween<Offset>(
                  begin: Offset.zero,
                  end: slideOutEndOffset ?? const Offset(-1, 0),
                )
                .chain(CurveTween(curve: Curves.easeInOut))
                .animate(secondaryAnimation);

        Widget animatedChild = SlideTransition(
          position: slideOut,
          child: child,
        );

        if (hasSlideIn) {
          final slideIn = Tween<Offset>(
            begin: slideInBeginOffset ?? const Offset(1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeInOut)).animate(animation);

          animatedChild = SlideTransition(
            position: slideIn,
            child: animatedChild,
          );
        }

        return animatedChild;
      },
    );
  }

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

    rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root_$sessionId');
    final homeBranchKey = GlobalKey<NavigatorState>(
      debugLabel: 'home_$sessionId',
    );
    final favBranchKey = GlobalKey<NavigatorState>(
      debugLabel: 'fav_$sessionId',
    );

    _cachedRouter = GoRouter(
      observers: [navTracker],
      initialLocation: initialLoc,
      initialExtra: initialEx,
      navigatorKey: rootNavigatorKey,
      routes: [
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: splashScreen,
          pageBuilder: (context, state) => _page(
            state: state,
            hasSlideIn: false,
            child: BlocProvider(
              create: (_) => user_di.sl<SplashCubit>()..gettingData(),
              child: SplashScreen(),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: onBoardingScreen,
          pageBuilder: (context, state) =>
              _page(state: state, child: OnBoardingScreen()),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: remindMeScreen,
          pageBuilder: (context, state) => _page(
            state: state,
            hasSlideIn: false,
            child: BlocProvider(
              create: (_) => user_di.sl<RemindMeCubit>()..getUserData(),
              child: RemindMeScreen(),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: registerScreen,
          pageBuilder: (context, state) {
            final bool? guestMode = state.extra as bool?;
            final String? goingFrom = navTracker.fromPath;
            Offset slideInOffset = const Offset(1, 0);

            if (guestMode == true) {
              slideInOffset = const Offset(0, 1);
            } else if (goingFrom == homeScreen ||
                goingFrom == favouriteScreen) {
              slideInOffset = const Offset(-1, 0);
            }

            return _page(
              state: state,
              slideInBeginOffset: slideInOffset,
              child: BlocProvider(
                create: (_) => user_di.sl<RegisterCubit>(),
                child: RegisterScreen(guestMode: guestMode),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: checkMailScreen,
          pageBuilder: (context, state) {
            final model = state.extra as EmailParametersModel;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<CheckMailCubit>()
                      ..sendMessage(email: model.email),
                child: CheckMailScreen(emailParametersModel: model),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: checkPhoneScreen,
          pageBuilder: (context, state) {
            final phone = state.extra as String;
            return _page(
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
          path: createAccountScreen,
          pageBuilder: (context, state) {
            final email = state.extra as String;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<CreateAccountCubit>(),
                child: CreateAccountScreen(email: email),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: mapScreen,
          pageBuilder: (context, state) {
            final map = state.extra as Map<String, dynamic>;
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<GoogleMapsCubit>()
                      ..onCameraIdle(initialLocation: initialLocation),
                child: MapScreen(initialLocation: initialLocation),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: searchPlacesScreen,
          pageBuilder: (context, state) => _page(
            state: state,
            child: BlocProvider(
              create: (_) => user_di.sl<SearchLocationCubit>(),
              child: SearchLocationScreen(),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: paymentPinScreen,
          pageBuilder: (context, state) => _page(
            state: state,
            child: BlocProvider(
              create: (_) => user_di.sl<PaymentPinCubit>(),
              child: PaymentPinScreen(),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: forgetPasswordScreen,
          pageBuilder: (context, state) => _page(
            state: state,
            child: BlocProvider(
              create: (_) => user_di.sl<ForgetPasswordCubit>(),
              child: ForgetPasswordScreen(),
            ),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: resetPasswordScreen,
          pageBuilder: (context, state) {
            final email = state.extra as String;
            final slideOutEndOffset = navTracker.toPath == registerScreen
                ? const Offset(0, -1)
                : const Offset(1, 0);

            return _page(
              state: state,
              slideOutEndOffset: slideOutEndOffset,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<ResetPasswordCubit>()
                      ..sendResetPasswordMessage(email: email),
                child: ResetPasswordScreen(email: email),
              ),
            );
          },
        ),
        StatefulShellRoute.indexedStack(
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state, navigationShell) {
            final bool? isGuestMode = state.extra as bool?;
            final String? goingTo = navTracker.toPath;
            final String? goingFrom = navTracker.fromPath;

            Offset slideInBeginOffset = const Offset(1, 0);
            Offset slideOutEndOffset = const Offset(-1, 0);

            if (isGuestMode == true &&
                (goingTo == registerScreen || goingFrom == registerScreen)) {
              slideInBeginOffset = Offset.zero;
              slideOutEndOffset = Offset.zero;
            }

            return _page(
              state: state,
              slideInBeginOffset: slideInBeginOffset,
              slideOutEndOffset: slideOutEndOffset,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<HomeLayoutCubit>()
                      ..retry(isGuestMode: isGuestMode ?? false),
                child: HomeLayout(navigationShell: navigationShell),
              ),
            );
          },
          branches: [
            StatefulShellBranch(
              navigatorKey: homeBranchKey,
              routes: [
                GoRoute(
                  path: homeScreen,
                  pageBuilder: (context, state) => _page(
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
              routes: [
                GoRoute(
                  path: favouriteScreen,
                  pageBuilder: (context, state) => _page(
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
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: editProfileScreen,
          pageBuilder: (context, state) => _page(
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
          pageBuilder: (context, state) {
            final partitionEntity = state.extra as PartitionEntity;
            return _page(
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
          pageBuilder: (context, state) {
            final entity = state.extra as ItemsScreenParametersEntity;
            final bool isGuestMode = AppConstants.user == null;
            final String? goingTo = navTracker.toPath;
            final String? goingFrom = navTracker.fromPath;

            Offset slideInBeginOffset = const Offset(1, 0);
            Offset slideOutEndOffset = const Offset(-1, 0);

            if (isGuestMode &&
                (goingTo == registerScreen || goingFrom == registerScreen)) {
              slideInBeginOffset = Offset.zero;
              slideOutEndOffset = Offset.zero;
            }

            return _page(
              state: state,
              slideInBeginOffset: slideInBeginOffset,
              slideOutEndOffset: slideOutEndOffset,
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
          pageBuilder: (context, state) => _page(
            state: state,
            child: BlocProvider(
              create: (_) => user_di.sl<CartCubit>()..start(),
              child: CartScreen(),
            ),
          ),
        ),
      ],
    );

    return _cachedRouter!;
  }
}

class NavTracker extends NavigatorObserver {
  String? fromPath;
  String? toPath;

  void _setPaths(String? from, String? to) {
    fromPath = from;
    toPath = to;
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    _setPaths(previousRoute?.settings.name, route.settings.name);
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _setPaths(route.settings.name, previousRoute?.settings.name);
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _setPaths(oldRoute?.settings.name, newRoute?.settings.name);
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    _setPaths(route.settings.name, previousRoute?.settings.name);
    super.didRemove(route, previousRoute);
  }
}

final NavTracker navTracker = NavTracker();
