import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/route_return_listener.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/router/animations/live_animation_navigation_flags.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart' as authentication_domain;
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/presentation.dart' as authentication_presentation;
import 'package:shopping/user/modules/authentication/features/authentication_test/screen/authentication_test_screen.dart';

import '../../controller/authentication_cubit.dart';
import '../main/authentication_main.dart';

class AuthenticationRoutes {
  static AppNavigatorObserver authenticationNavigatorObserver = AppNavigatorObserver();

  static const String splashScreen = RoutePaths.splashScreen;
  static const String registerScreen = RoutePaths.registerScreen;
  static const String forgetPasswordScreen = RoutePaths.forgetPasswordScreen;
  static const String verifyOtpScreen = RoutePaths.verifyOtpScreen;
  static const String resetPasswordScreen = RoutePaths.resetPasswordScreen;
  static const String rememberMeScreen = RoutePaths.rememberMeScreen;
  static const String authenticationTestResultScreen = '/authentication-test-result';

  static ShellRoute shell({required GetIt serviceLocator, required String Function(AuthenticationUserEntity authenticationUserEntity) getAuthenticatedDestination, required String Function() getGuestDestination, required GlobalKey<NavigatorState> rootNavigatorKey}) => ShellRoute(
    parentNavigatorKey: rootNavigatorKey,
    observers: [authenticationNavigatorObserver],
    builder: (BuildContext context, GoRouterState state, Widget child) {
      return BlocProvider(
        create: (BuildContext providerContext) => serviceLocator<AuthenticationCubit>(),
        child: AuthenticationMain(child: child),
      );
    },
    routes: [
      GoRoute(
        path: authenticationTestResultScreen,
        name: authenticationTestResultScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          final AuthenticationUserEntity? user =
              extra is AuthenticationUserEntity ? extra : null;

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
            create: (BuildContext splashContext) => serviceLocator<authentication_presentation.SplashCubit>()..start(),
            child: authentication_presentation.SplashScreen(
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
                    } else {
                      navigationContext.go(getAuthenticatedDestination(user), extra: user);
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
          child: BlocProvider(create: (BuildContext providerContext) => serviceLocator<authentication_presentation.RememberMeCubit>()..loadSavedAccount(), child: authentication_presentation.RememberMeScreen(getAuthenticatedDestination: getAuthenticatedDestination)),
        ),
      ),
      GoRoute(
        path: registerScreen,
        name: registerScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final bool? guestMode = state.extra as bool?;
          final authentication_presentation.RegisterCubit registerCubit =
              serviceLocator<authentication_presentation.RegisterCubit>();
          if (guestMode == true) {
            LiveAnimationNavigationFlagsManager.isTapingOnJoinUsToStartRegisterSlideUpAnimation.prepareForStartingAnimation();
          }
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => registerCubit,
              child: RouteReturnListener(
                routeObserver: authenticationNavigatorObserver,
                onRouteReturn: registerCubit.stopLoading,
                child: authentication_presentation.RegisterScreen(guestMode: guestMode, getAuthenticatedDestination: getAuthenticatedDestination, getGuestDestination: getGuestDestination),
              ),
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
              create: (BuildContext providerContext) => serviceLocator<authentication_presentation.ForgetPasswordCubit>(param1: initialEmail),
              child: const authentication_presentation.ForgetPasswordScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: verifyOtpScreen,
        name: verifyOtpScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final authentication_presentation.VerifyOtpScreenParameters parameters = state.extra as authentication_presentation.VerifyOtpScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => serviceLocator<authentication_presentation.VerifyOtpCubit>(param1: parameters.flow, param2: parameters.email),
              child: authentication_presentation.VerifyOtpScreen(email: parameters.email, flow: parameters.flow, registrationAttemptId: parameters.registrationAttemptId, getAuthenticatedDestination: getAuthenticatedDestination),
            ),
          );
        },
      ),
      GoRoute(
        path: resetPasswordScreen,
        name: resetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final authentication_presentation.ResetPasswordScreenParameters parameters = state.extra as authentication_presentation.ResetPasswordScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => serviceLocator<authentication_presentation.ResetPasswordCubit>(param1: parameters.accessToken),
              child: authentication_presentation.ResetPasswordScreen(email: parameters.email),
            ),
          );
        },
      ),
    ],
  );
}
