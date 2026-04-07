import 'package:dartz/dartz.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/chosen_location_latlng_adn_text_entity.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/create_account_screen.dart';
import 'package:shopping/user/features/authentication/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/authentication/forget_password/screen/forget_password_screen.dart';
import 'package:shopping/user/features/authentication/payment_pin/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/payment_pin/screen/payment_pin_screen.dart';
import 'package:shopping/user/features/authentication/register/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/screen/register_screen.dart';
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
import 'package:shopping/shared/features/google_maps/presentation/map/screen/map_screen.dart';
import 'package:shopping/shared/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/features/favorite/presentation/screen/favorites_screen.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/user/features/home/presentation/screen/home_screen.dart';
import '../../shared/methods/authentication_methods/email_check_and_send_verification/presentation/check_email/controller/check_email_cubit.dart';
import '../../shared/methods/authentication_methods/email_check_and_send_verification/presentation/check_email/screen/check_mail_screen.dart';
import '../../shared/methods/authentication_methods/phone_check_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import '../../shared/methods/authentication_methods/phone_check_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';
import '../../shared/shared_entities_and_models/items_screen_parameters/items_screen_parameters_entity.dart';
import '../features/favorite/presentation/controller/favorite_cubit.dart';
import '../features/home/presentation/controller/home_cubit.dart';
import '../features/splash/presentation/screen/splash_screen.dart';
import '../../shared/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import '../../shared/features/google_maps/presentation/search/screen/search_location_screen.dart';
import '../features/on_boarding/on_boarding_screen.dart';
import '../features/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

import '../features/home_layout/presentation/controller/home_layout_cubit.dart';
import '../features/home_layout/presentation/screen/home_layout.dart';
import 'constants.dart';

GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class Routes {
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

  static GoRouter createRouter(int sessionId) {
    // ✅ مهم جدًا: ما تعيدش إنشاء الراوتر طول ما sessionId ثابت
    if (_cachedRouter != null && _cachedSessionId == sessionId) {
      return _cachedRouter!;
    }

    _cachedRouter?.dispose();
    _cachedRouter = null;

    _cachedSessionId = sessionId;

    final initialLoc = nextInitialLocation;
    final initialEx = nextInitialExtra;

    // ✅ يتستخدم مرة واحدة فقط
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
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<SplashCubit>()..gettingData(),
                child: SplashScreen(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(position: slideOut, child: child);
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: onBoardingScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: OnBoardingScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: remindMeScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<RemindMeCubit>()..getUserData(),
                child: RemindMeScreen(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(position: slideOut, child: child);
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: registerScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final bool? guestMode = state.extra as bool?;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<RegisterCubit>(),
                child: RegisterScreen(guestMode: guestMode),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final bool? guestMode = state.extra as bool?;
                    Offset? slideInBeginOffset;

                    final String? goingFrom = navTracker.fromPath;

                    if (guestMode == true) {
                      slideInBeginOffset = const Offset(0, 1);
                    } else if (goingFrom == homeScreen ||
                        goingFrom == favouriteScreen) {
                      slideInBeginOffset = const Offset(-1, 0);
                    } else {
                      slideInBeginOffset = const Offset(1, 0);
                    }

                    final slideIn =
                        Tween<Offset>(
                              begin: slideInBeginOffset,
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: checkMailScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final EmailParametersModel emailParametersModel =
                state.extra as EmailParametersModel;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<CheckMailCubit>()
                      ..sendMessage(email: emailParametersModel.email),
                child: CheckMailScreen(
                  emailParametersModel: emailParametersModel,
                ),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: checkPhoneScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final String phone = state.extra as String;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<CheckPhoneCubit>()..sendMessage(phone: phone),
                child: CheckPhoneScreen(phone: phone),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: createAccountScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final String email = state.extra as String;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<CreateAccountCubit>(),
                child: CreateAccountScreen(email: email),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: mapScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final Map<String, dynamic> map =
                state.extra as Map<String, dynamic>;
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final Future<Either<Failure, Unit>> Function(
              ChosenLocationLatLngAndTextEntity,
            )?
            onUpdateLocation =
                map['onUpdateLocation']
                    as Future<Either<Failure, Unit>> Function(
                      ChosenLocationLatLngAndTextEntity,
                    )?;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<GoogleMapsCubit>()
                      ..onCameraIdle(initialLocation: initialLocation),
                child: MapScreen(
                  onUpdateLocation: onUpdateLocation,
                  initialLocation: initialLocation,
                ),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: searchPlacesScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<SearchLocationCubit>(),
                child: SearchLocationScreen(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: paymentPinScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<PaymentPinCubit>(),
                child: PaymentPinScreen(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: forgetPasswordScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<ForgetPasswordCubit>(),
                child: ForgetPasswordScreen(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: resetPasswordScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final String email = state.extra as String;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<ResetPasswordCubit>()
                      ..sendResetPasswordMessage(email: email),
                child: ResetPasswordScreen(email: email),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final String? goingTo = navTracker.toPath;
                    Offset? slideOutEndOffset;

                    if (goingTo == registerScreen) {
                      slideOutEndOffset = const Offset(0, -1);
                    } else {
                      slideOutEndOffset = const Offset(1, 0);
                    }

                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: slideOutEndOffset,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        StatefulShellRoute.indexedStack(
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state, navigationShell) {
            final bool? isGuestMode = state.extra as bool?;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<HomeLayoutCubit>()
                      ..retry(isGuestMode: isGuestMode ?? false),
                child: HomeLayout(navigationShell: navigationShell),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final bool? isGuestMode = state.extra as bool?;
                    final String? goingTo = navTracker.toPath;
                    final String? goingFrom = navTracker.fromPath;
                    Offset? slideInBeginOffset;
                    Offset? slideOutEndOffset;

                    if (isGuestMode == true && goingTo == registerScreen) {
                      slideInBeginOffset = Offset.zero;
                      slideOutEndOffset = Offset.zero;
                    } else if (isGuestMode == true &&
                        goingFrom == registerScreen) {
                      slideInBeginOffset = Offset.zero;
                      slideOutEndOffset = Offset.zero;
                    } else {
                      slideInBeginOffset = const Offset(1, 0);
                      slideOutEndOffset = const Offset(-1, 0);
                    }

                    final slideIn =
                        Tween<Offset>(
                              begin: slideInBeginOffset,
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: slideOutEndOffset,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
          branches: [
            StatefulShellBranch(
              navigatorKey: homeBranchKey,
              routes: [
                GoRoute(
                  path: homeScreen,
                  pageBuilder: (context, state) {
                    return CustomTransitionPage(
                      name: state.matchedLocation,
                      key: state.pageKey,
                      transitionDuration: const Duration(milliseconds: 300),
                      child: BlocProvider(
                        create: (_) =>
                            user_di.sl<HomeCubit>()..getHomeScreenData(),
                        child: HomeScreen(),
                      ),
                      transitionsBuilder:
                          (context, animation, secondary, child) {
                            final slideIn =
                                Tween(
                                      begin: const Offset(1, 0),
                                      end: Offset.zero,
                                    )
                                    .chain(CurveTween(curve: Curves.easeInOut))
                                    .animate(animation);

                            final slideOut =
                                Tween(
                                      begin: Offset.zero,
                                      end: const Offset(-1, 0),
                                    )
                                    .chain(CurveTween(curve: Curves.easeInOut))
                                    .animate(secondary);

                            return SlideTransition(
                              position: slideIn,
                              child: SlideTransition(
                                position: slideOut,
                                child: child,
                              ),
                            );
                          },
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: favBranchKey,
              routes: [
                GoRoute(
                  path: favouriteScreen,
                  pageBuilder: (context, state) {
                    return CustomTransitionPage(
                      name: state.matchedLocation,
                      key: state.pageKey,
                      transitionDuration: const Duration(milliseconds: 300),
                      child: BlocProvider(
                        create: (_) =>
                            user_di.sl<FavoriteCubit>()..getLikedItems(),
                        child: FavoritesScreen(),
                      ),
                      transitionsBuilder:
                          (context, animation, secondary, child) {
                            final slideIn =
                                Tween(
                                      begin: const Offset(1, 0),
                                      end: Offset.zero,
                                    )
                                    .chain(CurveTween(curve: Curves.easeInOut))
                                    .animate(animation);

                            final slideOut =
                                Tween(
                                      begin: Offset.zero,
                                      end: const Offset(-1, 0),
                                    )
                                    .chain(CurveTween(curve: Curves.easeInOut))
                                    .animate(secondary);

                            return SlideTransition(
                              position: slideIn,
                              child: SlideTransition(
                                position: slideOut,
                                child: child,
                              ),
                            );
                          },
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: editProfileScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<EditProfileCubit>(),
                child: EditProfileScreen(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: brandsScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final PartitionEntity partitionEntity =
                state.extra as PartitionEntity;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) =>
                    user_di.sl<BrandsCubit>()
                      ..getBrands(partitionEntity: partitionEntity),
                child: UserBrandsScreen(partitionEntity: partitionEntity),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: brandItemsScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final ItemsScreenParametersEntity itemsScreenParametersEntity =
                state.extra as ItemsScreenParametersEntity;
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<BrandItemsCubit>()
                  ..getCategories(
                    partitionId: itemsScreenParametersEntity.partitionId,
                    brandEntity: itemsScreenParametersEntity.brandEntity,
                  ),
                child: BrandItemsScreen(
                  itemsScreenParametersEntity: itemsScreenParametersEntity,
                ),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final bool isGuestMode = Constants.user == null;
                    final String? goingTo = navTracker.toPath;
                    final String? goingFrom = navTracker.fromPath;
                    Offset? slideInBeginOffset;
                    Offset? slideOutEndOffset;

                    if (isGuestMode == true && goingTo == registerScreen) {
                      slideInBeginOffset = Offset.zero;
                      slideOutEndOffset = Offset.zero;
                    } else if (isGuestMode == true &&
                        goingFrom == registerScreen) {
                      slideInBeginOffset = Offset.zero;
                      slideOutEndOffset = Offset.zero;
                    } else {
                      slideInBeginOffset = const Offset(1, 0);
                      slideOutEndOffset = const Offset(-1, 0);
                    }

                    final slideIn =
                        Tween<Offset>(
                              begin: slideInBeginOffset,
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: slideOutEndOffset,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: cartScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return CustomTransitionPage(
              name: state.matchedLocation,
              fullscreenDialog: false,
              transitionDuration: const Duration(milliseconds: 300),
              key: state.pageKey,
              child: BlocProvider(
                create: (_) => user_di.sl<CartCubit>()..start(),
                child: CartScreen(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(animation);

                    final slideOut =
                        Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1, 0),
                            )
                            .chain(CurveTween(curve: Curves.easeInOut))
                            .animate(secondaryAnimation);

                    return SlideTransition(
                      position: slideIn,
                      child: SlideTransition(position: slideOut, child: child),
                    );
                  },
            );
          },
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
