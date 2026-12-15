import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/router/animations/live_animation_navigation_flags.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart' as authentication_domain;
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/features/authentication_test/screen/authentication_test_screen.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/screen/forget_password_screen.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/screen/register_screen.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/controller/remember_me_cubit.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/screen/remember_me_screen.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/screen/reset_password_screen.dart';
import 'package:shopping/user/modules/authentication/features/splash/controller/splash_cubit.dart';
import 'package:shopping/user/modules/authentication/features/splash/screen/splash_screen.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_cubit.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/screen/verify_otp_screen.dart';

import '../../controller/authentication_cubit.dart';
import '../main/authentication_main.dart';

class AuthenticationRoutes {

  static const String splashScreen = RoutePaths.splashScreen;
  static const String registerScreen = RoutePaths.registerScreen;
  static const String forgetPasswordScreen = RoutePaths.forgetPasswordScreen;
  static const String verifyOtpScreen = RoutePaths.verifyOtpScreen;
  static const String resetPasswordScreen = RoutePaths.resetPasswordScreen;
  static const String rememberMeScreen = RoutePaths.rememberMeScreen;
  static const String authenticationTestResultScreen = RoutePaths.authenticationTestResultScreen;

  static ShellRoute shell({required GetIt serviceLocator, required GlobalKey<NavigatorState> rootNavigatorKey, required AppNavigatorObserver rootNavigatorObserver}) => ShellRoute(
    parentNavigatorKey: rootNavigatorKey,
    notifyRootObserver: true,
    pageBuilder: (BuildContext context, GoRouterState state, Widget child) {
      return RouteAnimationManager.buildTransitionPage(
        state: state,
        child: BlocProvider(
          create: (BuildContext providerContext) => serviceLocator<AuthenticationCubit>(),
          child: AuthenticationMain(child: child),
        ),
      );
    },
    routes: [
      GoRoute(
        path: authenticationTestResultScreen,
        name: authenticationTestResultScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          final AuthenticationUserEntity? user = extra is AuthenticationUserEntity ? extra : null;

          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: AuthenticationTestScreen(
              user: user,
              onLogout: () async {
                final String? logoutRoute = await AppConstants.appCubit.logout();
                if (logoutRoute == null) return;
                RouteSessionResetManager.resetTo(logoutRoute);
              },
            ),
          );
        },
      ),
      GoRoute(
        path: splashScreen,
        name: splashScreen,
        pageBuilder: (BuildContext context, GoRouterState state) => RouteAnimationManager.buildTransitionPage(
          state: state,
          child: BlocProvider(
            create: (BuildContext splashContext) => serviceLocator<SplashCubit>()..start(),
            child: SplashScreen(
              onNavigate: (BuildContext navigationContext, authentication_domain.AuthenticationStartupResolutionEntity resolution) {
                switch (resolution.destination) {
                  case authentication_domain.AuthenticationStartupDestination.onboarding:
                    navigationContext.go(RoutePaths.onBoardingScreen);
                    break;
                  case authentication_domain.AuthenticationStartupDestination.register:
                    navigationContext.go(registerScreen);
                    break;
                  case authentication_domain.AuthenticationStartupDestination.rememberedAccount:
                    navigationContext.go(rememberMeScreen);
                    break;
                  case authentication_domain.AuthenticationStartupDestination.home:
                    final AuthenticationUserEntity? user = resolution.authenticationUserEntity;
                    if (user == null) {
                      navigationContext.go(registerScreen);
                    } else if (user.isAnonymous) {
                      navigationContext.go(RoutePaths.homeScreen, extra: user);
                    } else if (!user.remotePreferences.basicInfoSkipped) {
                      navigationContext.go(RoutePaths.basicInfoScreen, extra: user);
                    } else if (!user.remotePreferences.atLeastOneLocationSkipped) {
                      navigationContext.go(RoutePaths.atLeastOneLocationScreen, extra: user);
                    } else {
                      navigationContext.go(RoutePaths.authenticationTestResultScreen, extra: user);
                    }
                    break;
                }
              },
            ),
          ),
        ),
      ),
      GoRoute(
        path: rememberMeScreen,
        name: rememberMeScreen,
        pageBuilder: (BuildContext context, GoRouterState state) => RouteAnimationManager.buildTransitionPage(
          state: state,
          child: BlocProvider(
            create: (BuildContext providerContext) => serviceLocator<RememberMeCubit>()..loadSavedAccount(),
            child: const RememberMeScreen(),
          ),
        ),
      ),
      GoRoute(
        path: registerScreen,
        name: registerScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final bool? guestMode = state.extra as bool?;
          final RegisterCubit registerCubit = serviceLocator<RegisterCubit>();
          if (guestMode == true) {
            LiveAnimationNavigationFlagsManager.isTapingOnJoinUsToStartRegisterSlideUpAnimation.prepareForStartingAnimation();
          }
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => registerCubit,
              child: RegisterScreen(guestMode: guestMode, rootNavigatorObserver: rootNavigatorObserver,),
            ),
          );
        },
      ),
      GoRoute(
        path: forgetPasswordScreen,
        name: forgetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final String? initialEmail = state.extra is String ? state.extra as String : null;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => serviceLocator<ForgetPasswordCubit>(param1: initialEmail),
              child: const ForgetPasswordScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: verifyOtpScreen,
        name: verifyOtpScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final VerifyOtpScreenParameters parameters = state.extra as VerifyOtpScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => serviceLocator<VerifyOtpCubit>(param1: parameters.flow, param2: parameters.email),
              child: VerifyOtpScreen(email: parameters.email, flow: parameters.flow, registrationAttemptId: parameters.registrationAttemptId),
            ),
          );
        },
      ),
      GoRoute(
        path: resetPasswordScreen,
        name: resetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final ResetPasswordScreenParameters parameters = state.extra as ResetPasswordScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => serviceLocator<ResetPasswordCubit>(param1: parameters.accessToken),
              child: ResetPasswordScreen(email: parameters.email),
            ),
          );
        },
      ),
    ],
  );
}
