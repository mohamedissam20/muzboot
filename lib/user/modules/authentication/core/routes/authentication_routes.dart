import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/router/animations/route_animation_flags.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart' as authentication_domain;
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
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
        path: AuthenticationRoutePaths.splashScreen,
        name: AuthenticationRoutePaths.splashScreen,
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
                    navigationContext.go(AuthenticationRoutePaths.registerScreen);
                    break;
                  case authentication_domain.AuthenticationStartupDestination.rememberedAccount:
                    navigationContext.go(AuthenticationRoutePaths.rememberMeScreen);
                    break;
                  case authentication_domain.AuthenticationStartupDestination.home:
                    final AuthenticationUserEntity? user = resolution.authenticationUserEntity;
                    if (user == null) {
                      navigationContext.go(AuthenticationRoutePaths.registerScreen);
                    } else {
                      final String destination = serviceLocator<AuthenticationCubit>().successLoginDestinationFromRememberMeOfFromRegister(user: user);
                      navigationContext.go(destination, extra: user);
                    }
                    break;
                }
              },
            ),
          ),
        ),
      ),
      GoRoute(
        path: AuthenticationRoutePaths.rememberMeScreen,
        name: AuthenticationRoutePaths.rememberMeScreen,
        pageBuilder: (BuildContext context, GoRouterState state) => RouteAnimationManager.buildTransitionPage(
          state: state,
          child: BlocProvider(create: (BuildContext providerContext) => serviceLocator<RememberMeCubit>()..loadSavedAccount(), child: const RememberMeScreen()),
        ),
      ),
      GoRoute(
        path: AuthenticationRoutePaths.registerScreen,
        name: AuthenticationRoutePaths.registerScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final bool? guestMode = state.extra as bool?;
          final RegisterCubit registerCubit = serviceLocator<RegisterCubit>();
          if (guestMode == true) {
            RouteAnimationFlagsManager.isOpeningRegisterFromOnboarding = true;
          }
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => registerCubit,
              child: RegisterScreen(guestMode: guestMode, rootNavigatorObserver: rootNavigatorObserver),
            ),
          );
        },
      ),
      GoRoute(
        path: AuthenticationRoutePaths.forgetPasswordScreen,
        name: AuthenticationRoutePaths.forgetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final String? initialEmail = state.extra is String ? state.extra as String : null;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => serviceLocator<ForgetPasswordCubit>(param1: initialEmail),
              child: ForgetPasswordScreen(rootNavigatorObserver: rootNavigatorObserver),
            ),
          );
        },
      ),
      GoRoute(
        path: AuthenticationRoutePaths.verifyOtpScreen,
        name: AuthenticationRoutePaths.verifyOtpScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final VerifyOtpScreenParameters parameters = state.extra as VerifyOtpScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) => serviceLocator<VerifyOtpCubit>(param1: parameters.flow, param2: parameters.email),
              child: VerifyOtpScreen(email: parameters.email, flow: parameters.flow, rootNavigatorObserver: rootNavigatorObserver, registrationAttemptId: parameters.registrationAttemptId),
            ),
          );
        },
      ),
      GoRoute(
        path: AuthenticationRoutePaths.resetPasswordScreen,
        name: AuthenticationRoutePaths.resetPasswordScreen,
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
