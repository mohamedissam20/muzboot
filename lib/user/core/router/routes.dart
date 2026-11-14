import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/features/authentication/create_account/feature.dart';
import 'package:shopping/user/features/authentication/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/authentication/forget_password/screen/forget_password_screen.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/screen/payment_pin_screen.dart';
import 'package:shopping/user/features/authentication/register/register.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_cubit.dart';
import 'package:shopping/user/features/authentication/remind_me/screen/remind_me_screen.dart';
import 'package:shopping/user/features/authentication/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/features/authentication/reset_password/screen/reset_password_screen.dart';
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
import 'package:shopping/user/features/authentication/splash/feature.dart';
import '../../features/favorite/presentation/controller/favorite_cubit.dart';
import '../../features/home/presentation/controller/home_cubit.dart';
import '../../features/on_boarding/on_boarding_screen.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

import '../../features/home_layout/controller/home_layout_cubit.dart';
import '../../features/home_layout/screen/home_layout.dart';
import '../../features/authentication/check_email_and_send_verification/presentation/presentation.dart';
import '../../features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import '../../features/google_maps/presentation/map/screen/map_screen.dart';
import '../../features/google_maps/presentation/search/controller/search_location_cubit.dart';
import '../../features/google_maps/presentation/search/screen/search_location_screen.dart';
import '../../features/google_maps/domain/entities/searched_location_entity.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../../features/check_phone_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';
import '../features/user_data/domain/entities/user_data_entity.dart';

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
  static const String chatScreen = "/chatScreen";
  static const String chatDetailsScreen = "/chatDetailsScreen";

  static final ValueNotifier<int> session = ValueNotifier<int>(0);

  static String nextInitialLocation = splashScreen;
  static Object? nextInitialExtra;

  static bool
  _isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation =
      false;
  static bool isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations = false;

  static void resetTo(String location, {Object? extra, String? comingFrom}) {
    _isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation =
        true;
    navTracker.fromPath = comingFrom;
    navTracker.toPath = location;
    nextInitialLocation = location;
    nextInitialExtra = extra;
    session.value++;
  }

  static int? _cachedSessionId;
  static GoRouter? _cachedRouter;

  static bool _freezeRegisterBackgroundScreenWhileJoinUs({
    required String? comingFrom,
    required String? goingTo,
  }) {
    final List<String> authScreensWhichCanMoveFromItToRegisterScreen = [
      onBoardingScreen,
      splashScreen,
      checkMailScreen,
      checkPhoneScreen,
      createAccountScreen,
      forgetPasswordScreen,
      resetPasswordScreen,
      remindMeScreen,
    ];
    final bool ifComingFromOrGoingToAuthScreens =
        authScreensWhichCanMoveFromItToRegisterScreen.contains(comingFrom) ||
        authScreensWhichCanMoveFromItToRegisterScreen.contains(goingTo);

    return isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations == false &&
        !ifComingFromOrGoingToAuthScreens &&
        (goingTo == registerScreen || comingFrom == registerScreen) &&
        _isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation ==
            false;
  }

  static void _handleTheCaseWhenTheUserIsGuestAndPressJoinUsButton({
    required String? comingFrom,
    required String? goingTo,
    required Function(Offset?) slideOutEndOffset,
  }) {
    final bool freezeRegisterBackgroundScreenWhileJoinUs =
        _freezeRegisterBackgroundScreenWhileJoinUs(
          comingFrom: comingFrom,
          goingTo: goingTo,
        );

    if (freezeRegisterBackgroundScreenWhileJoinUs) {
      slideOutEndOffset(Offset.zero);
    }
  }

  static void
  _handleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout({
    required String? comingFrom,
    required String? goingTo,
    required Function(Offset?) slideInBeginOffset,
    required Function(Offset?) slideOutEndOffset,
  }) {
    if ((comingFrom == resetPasswordScreen && goingTo == registerScreen) ||
        (_isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation &&
            ((goingTo == registerScreen && comingFrom != remindMeScreen) ||
                goingTo == remindMeScreen))) {
      slideInBeginOffset(const Offset(-1, 0));
      slideOutEndOffset(const Offset(1, 0));
    }
  }

  static void _handleSpecialAnimationsWhichDoseNotNeedExtraParams({
    required String? goingTo,
    required String? comingFrom,
    required Function(Offset?) slideInBeginOffset,
    required Function(Offset?) slideOutEndOffset,
  }) {
    // handle the case when the user is guest and press join us button
    _handleTheCaseWhenTheUserIsGuestAndPressJoinUsButton(
      comingFrom: comingFrom,
      goingTo: goingTo,
      slideOutEndOffset: slideOutEndOffset,
    );

    // handle the case when come from reset password screen to register screen
    _handleTheCaseWhenComeFromResetPasswordScreenToRegisterScreenAndComeBackAnimationWhenLogout(
      comingFrom: comingFrom,
      goingTo: goingTo,
      slideInBeginOffset: slideInBeginOffset,
      slideOutEndOffset: slideOutEndOffset,
    );
  }

  static bool _animationListenerAttached = false;

  static bool _shouldResetNavigationFlags() =>
      _isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation ==
          true ||
      isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations == true;

  static void _resetAnimationFlags() {
    _isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation =
        false;
    isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations = false;
  }

  static void _resetFlagsAfterAnimation(
    Animation<double> animation, {
    required bool shouldReset,
  }) {
    if (!shouldReset || _animationListenerAttached) {
      return;
    }

    _animationListenerAttached = true;

    void listener(AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _resetAnimationFlags();
        _animationListenerAttached = false;
        animation.removeStatusListener(listener);
      }
    }

    animation.addStatusListener(listener);
  }

  static void _configureRouteTransitionOffsets({
    required String? goingTo,
    required String? comingFrom,
    required void Function(Offset?) onSlideInBegin,
    required void Function(Offset?) onSlideOutEnd,
  }) {
    _handleSpecialAnimationsWhichDoseNotNeedExtraParams(
      comingFrom: comingFrom,
      goingTo: goingTo,
      slideInBeginOffset: onSlideInBegin,
      slideOutEndOffset: onSlideOutEnd,
    );
  }

  static CustomTransitionPage _page({
    required GoRouterState state,
    required Widget child,
    Offset? slideInBeginOffset,
  }) {
    return CustomTransitionPage(
      name: state.name ?? state.matchedLocation,
      key: state.pageKey,
      fullscreenDialog: false,
      transitionDuration: transitionDuration,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset? slideOutEndOffset;
        final String? goingTo = navTracker.toPath;
        final String? comingFrom = navTracker.fromPath;

        _resetFlagsAfterAnimation(animation, shouldReset: _shouldResetNavigationFlags());

        if (comingFrom == splashScreen) {
          return AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (context, child) {
              return ClipPath(
                clipper: CircularRevealClipper(revealPercent: animation.value),
                child: child,
              );
            },
          );
        }

        _configureRouteTransitionOffsets(
          comingFrom: comingFrom,
          goingTo: goingTo,
          onSlideInBegin: (Offset? offset) {
            slideInBeginOffset ??= offset;
          },
          onSlideOutEnd: (Offset? offset) {
            slideOutEndOffset = offset;
          },
        );

        final slideOut = Tween<Offset>(
          begin: Offset.zero,
          end: slideOutEndOffset ?? const Offset(-1, 0),
        )
            .chain(CurveTween(curve: Curves.easeInOut))
            .animate(secondaryAnimation);

        final slideIn = Tween<Offset>(
          begin: slideInBeginOffset ?? const Offset(1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut)).animate(animation);

        return SlideTransition(
          position: slideIn,
          child: SlideTransition(position: slideOut, child: child),
        );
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

    final homeBranchKey = GlobalKey<NavigatorState>();
    final favBranchKey = GlobalKey<NavigatorState>();
    final conversationsBranchKey = GlobalKey<NavigatorState>();

    final rootObserver = AppNavigatorObserver();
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
          pageBuilder: (context, state) => _page(
            state: state,
            child: BlocProvider(
              create: (splashContext) =>
                  user_di.sl<SplashCubit>()..gettingData(),
              child: SplashScreen(
                onNavigate: (
                  BuildContext navigationContext,
                  SplashResolutionEntity resolution,
                ) {
                  switch (resolution.destination) {
                    case SplashDestination.onBoarding:
                      navigationContext.go(onBoardingScreen);
                      break;
                    case SplashDestination.register:
                      navigationContext.go(registerScreen);
                      break;
                    case SplashDestination.remindMe:
                      navigationContext.go(remindMeScreen);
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
          pageBuilder: (context, state) =>
              _page(state: state, child: OnBoardingScreen()),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: remindMeScreen,
          name: remindMeScreen,
          pageBuilder: (context, state) {
            final UserDataEntity? user = state.extra as UserDataEntity?;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<RemindMeCubit>()..getUserData(userData: user),
                child: RemindMeScreen(userDataEntity: user),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: registerScreen,
          name: registerScreen,
          pageBuilder: (context, state) {
            final bool? guestMode = state.extra as bool?;

            Offset? slideInOffset;

            if (guestMode == true) {
              slideInOffset = const Offset(0, 1);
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
          name: checkMailScreen,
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
          name: checkPhoneScreen,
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
          name: createAccountScreen,
          pageBuilder: (context, state) {
            final email = state.extra as String;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<CreateAccountCubit>(),
                child: CreateAccountScreen(
                  email: email,
                  onSelectLocation: (mapContext) async {
                    final result = await mapContext.push(
                      Routes.mapScreen,
                      extra: {'initialLocation': null, 'selectionOnly': true},
                    );
                    if (result is LocationLatLngAndDisplayNameEntity) {
                      return CreateAccountLocationEntity(
                        latitude: result.lat,
                        longitude: result.lon,
                        displayName: result.displayName,
                      );
                    }
                    return null;
                  },
                  onSuccess: (userDataEntity) => Routes.resetTo(
                    Routes.paymentPinScreen,
                    comingFrom: Routes.createAccountScreen,
                    extra: userDataEntity,
                  ),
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
            final map = state.extra as Map<String, dynamic>;
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final bool selectionOnly = map['selectionOnly'] as bool? ?? false;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<GoogleMapsCubit>(param1: selectionOnly)
                      ..onCameraIdle(initialLocation: initialLocation),
                child: MapScreen(initialLocation: initialLocation),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: searchPlacesScreen,
          name: searchPlacesScreen,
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
          name: paymentPinScreen,
          pageBuilder: (context, state) {
            final UserDataEntity user = state.extra as UserDataEntity;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) => user_di.sl<PaymentPinCubit>(),
                child: PaymentPinScreen(userDataEntity: user),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: forgetPasswordScreen,
          name: forgetPasswordScreen,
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
          name: resetPasswordScreen,
          pageBuilder: (context, state) {
            final email = state.extra as String;
            return _page(
              state: state,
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
          notifyRootObserver: true,
          pageBuilder: (context, state, navigationShell) {
            final UserDataEntity? user = state.extra as UserDataEntity?;
            return _page(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<HomeLayoutCubit>()..retry(userData: user),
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
              observers: [favoriteObserver],
              routes: [
                GoRoute(
                  path: favouriteScreen,
                  name: favouriteScreen,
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
            StatefulShellBranch(
              navigatorKey: conversationsBranchKey,
              observers: [conversationsObserver],
              routes: [
                GoRoute(
                  path: chatScreen,
                  name: chatScreen,
                  pageBuilder: (context, state) => _page(
                    state: state,
                    child: BlocProvider(
                      create: (_) => user_di.sl<ConversationsCubit>()..start(),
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
          name: brandsScreen,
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
          name: brandItemsScreen,
          pageBuilder: (context, state) {
            final entity = state.extra as ItemsScreenParametersEntity;
            return _page(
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
          pageBuilder: (context, state) => _page(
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
            final params = state.extra is ChatParameters
                ? state.extra as ChatParameters
                : ChatParameters(
                    conversationId: state.uri.queryParameters['id'] ?? '',
                  );
            return _page(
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

class NavTracker {
  String? fromPath;
  String? toPath;

  void update({required String? from, required String? to}) {
    if (from == to) return;

    fromPath = from;
    toPath = to;
  }
}

final navTracker = NavTracker();

class AppNavigatorObserver extends NavigatorObserver {
  String? _path(Route<dynamic>? route) {
    return route?.settings.name;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute == null) {
      return;
    }

    navTracker.update(from: _path(previousRoute), to: _path(route));
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    navTracker.update(from: _path(route), to: _path(previousRoute));
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    navTracker.update(from: _path(oldRoute), to: _path(newRoute));
  }
}

class CircularRevealClipper extends CustomClipper<Path> {
  final double revealPercent;

  CircularRevealClipper({required this.revealPercent});

  @override
  Path getClip(Size size) {
    final center = Offset(size.width / 2, size.height / 2); // 👈 المنتصف

    final maxRadius = sqrt(size.width * size.width + size.height * size.height);

    final radius = maxRadius * revealPercent;

    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(CircularRevealClipper oldClipper) {
    return oldClipper.revealPercent != revealPercent;
  }
}
