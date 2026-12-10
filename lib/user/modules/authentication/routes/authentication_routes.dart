import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/animations/live_animation_navigation_flags.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart'
    as authentication_domain;
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/presentation.dart'
    as authentication_presentation;
import 'package:shopping/user/injection_container.dart' as user_di;

import '../controller/authentication_cubit.dart';
import '../main/authentication_main.dart';

class AuthenticationRoutes {
  static const String splashScreen = RoutePaths.splashScreen;
  static const String registerScreen = RoutePaths.registerScreen;
  static const String forgetPasswordScreen = RoutePaths.forgetPasswordScreen;
  static const String verifyOtpScreen = RoutePaths.verifyOtpScreen;
  static const String resetPasswordScreen = RoutePaths.resetPasswordScreen;
  static const String rememberMeScreen = RoutePaths.rememberMeScreen;

  static ShellRoute get shell => ShellRoute(
    builder: (BuildContext context, GoRouterState state, Widget child) {
      return BlocProvider(
        create: (BuildContext providerContext) =>
            user_di.sl<AuthenticationCubit>(),
        child: AuthenticationMain(child: child),
      );
    },
    routes: [
      GoRoute(
        path: splashScreen,
        name: splashScreen,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext splashContext) =>
                    user_di.sl<authentication_presentation.SplashCubit>()
                      ..start(),
                child: authentication_presentation.SplashScreen(
                  onNavigate: (
                    BuildContext navigationContext,
                    authentication_domain.AuthenticationStartupResolutionEntity
                    resolution,
                  ) {
                    switch (resolution.destination) {
                      case authentication_domain
                            .AuthenticationStartupDestination.onboarding:
                        navigationContext.go(RoutePaths.onBoardingScreen);
                        break;
                      case authentication_domain
                            .AuthenticationStartupDestination.register:
                        navigationContext.go(registerScreen);
                        break;
                      case authentication_domain
                            .AuthenticationStartupDestination.rememberedAccount:
                        navigationContext.go(rememberMeScreen);
                        break;
                      case authentication_domain
                            .AuthenticationStartupDestination.home:
                        final AuthenticationUserEntity? user =
                            resolution.authenticationUserEntity;
                        if (user == null) {
                          navigationContext.go(registerScreen);
                        } else {
                          navigationContext.go(
                            RoutePaths.homeScreen,
                            extra: user,
                          );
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
        pageBuilder: (BuildContext context, GoRouterState state) =>
            RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext providerContext) =>
                    user_di.sl<authentication_presentation.RememberMeCubit>()
                      ..loadSavedAccount(),
                child: const authentication_presentation.RememberMeScreen(),
              ),
            ),
      ),
      GoRoute(
        path: registerScreen,
        name: registerScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final bool? guestMode = state.extra as bool?;
          if (guestMode == true) {
            LiveAnimationNavigationFlagsManager
                .isTapingOnJoinUsToStartRegisterSlideUpAnimation
                .prepareForStartingAnimation();
          }
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) =>
                  user_di.sl<authentication_presentation.RegisterCubit>(),
              child: authentication_presentation.RegisterScreen(
                guestMode: guestMode,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: forgetPasswordScreen,
        name: forgetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext providerContext) =>
                    user_di.sl<authentication_presentation.ForgetPasswordCubit>(),
                child: const authentication_presentation.ForgetPasswordScreen(),
              ),
            ),
      ),
      GoRoute(
        path: verifyOtpScreen,
        name: verifyOtpScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final authentication_presentation.VerifyOtpScreenParameters
          parameters =
              state.extra
                  as authentication_presentation.VerifyOtpScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => user_di
                  .sl<authentication_presentation.VerifyOtpCubit>(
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
        path: resetPasswordScreen,
        name: resetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final authentication_presentation.ResetPasswordScreenParameters
          parameters =
              state.extra
                  as authentication_presentation.ResetPasswordScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => user_di
                  .sl<authentication_presentation.ResetPasswordCubit>(
                    param1: parameters.accessToken,
                  ),
              child: authentication_presentation.ResetPasswordScreen(
                email: parameters.email,
              ),
            ),
          );
        },
      ),
    ],
  );
}
