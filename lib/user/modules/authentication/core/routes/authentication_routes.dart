import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/router/animations/guest_register_slide_up_animation_tracker.dart';
import 'package:shopping/user/core/router/animations/route_animation_flags.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/screen/forget_password_screen.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/screen/register_screen.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/controller/remember_me_cubit.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/screen/remember_me_screen.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/screen/reset_password_screen.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_cubit.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/screen/verify_otp_screen.dart';

import 'package:shopping/user/modules/authentication/core/controller/authentication_cubit.dart';
import '../main/authentication_main.dart';

class AuthenticationRoutes {
  static ShellRoute shell({
    required GetIt serviceLocator,
    required GlobalKey<NavigatorState> rootNavigatorKey,
    required AppNavigatorObserver rootNavigatorObserver,
  }) => ShellRoute(
    parentNavigatorKey: rootNavigatorKey,
    notifyRootObserver: true,
    pageBuilder: (BuildContext context, GoRouterState state, Widget child) {
      return RouteAnimationManager.buildTransitionPage(
        state: state,
        child: BlocProvider(
          create: (BuildContext providerContext) =>
              serviceLocator<AuthenticationCubit>(),
          child: AuthenticationMain(child: child),
        ),
      );
    },
    routes: [
      GoRoute(
        path: AuthenticationRoutePaths.rememberMeScreen,
        name: AuthenticationRoutePaths.rememberMeScreen,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider(
                create: (BuildContext providerContext) {
                  final SessionEntity? initialSession =
                      state.extra is SessionEntity
                      ? state.extra as SessionEntity
                      : null;
                  return serviceLocator<RememberMeCubit>(param1: initialSession)
                    ..loadSavedAccount();
                },
                child: const RememberMeScreen(),
              ),
            ),
      ),
      GoRoute(
        path: AuthenticationRoutePaths.registerScreen,
        name: AuthenticationRoutePaths.registerScreen,
        onExit: (BuildContext context, GoRouterState state) {
          GuestRegisterSlideUpAnimationTracker
              .removeGuestRegisterSlideUpRoute(
            pageKey: state.pageKey.value,
          );
          return true;
        },
        pageBuilder: (BuildContext context, GoRouterState state) {
          final bool? guestMode = state.extra as bool?;
          // GoRouter can rebuild pages already in the stack, so mark each route only once.
          if (guestMode == true &&
              GuestRegisterSlideUpAnimationTracker
                  .registerGuestRegisterSlideUpRouteOnce(
                pageKey: state.pageKey.value,
              )) {
            RouteAnimationFlagsManager.isOpeningRegisterInGuestMode = true;
          }
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) =>
                  serviceLocator<RegisterCubit>(),
              child: RegisterScreen(
                guestMode: guestMode,
                rootNavigatorObserver: rootNavigatorObserver,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AuthenticationRoutePaths.forgetPasswordScreen,
        name: AuthenticationRoutePaths.forgetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final String? initialEmail = state.extra is String
              ? state.extra as String
              : null;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) =>
                  serviceLocator<ForgetPasswordCubit>(param1: initialEmail),
              child: ForgetPasswordScreen(
                rootNavigatorObserver: rootNavigatorObserver,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AuthenticationRoutePaths.verifyOtpScreen,
        name: AuthenticationRoutePaths.verifyOtpScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final VerifyOtpScreenParameters parameters =
              state.extra as VerifyOtpScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) =>
                  serviceLocator<VerifyOtpCubit>(
                    param1: parameters.flow,
                    param2: parameters.email,
                  ),
              child: VerifyOtpScreen(
                email: parameters.email,
                flow: parameters.flow,
                rootNavigatorObserver: rootNavigatorObserver,
                registrationAttemptId: parameters.registrationAttemptId,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AuthenticationRoutePaths.resetPasswordScreen,
        name: AuthenticationRoutePaths.resetPasswordScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final ResetPasswordScreenParameters parameters =
              state.extra as ResetPasswordScreenParameters;
          return RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext providerContext) =>
                  serviceLocator<ResetPasswordCubit>(
                    param1: parameters.accessToken,
                  ),
              child: ResetPasswordScreen(email: parameters.email),
            ),
          );
        },
      ),
    ],
  );
}
