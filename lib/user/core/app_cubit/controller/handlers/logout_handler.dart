import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/logout_use_case.dart';

import '../../../router/animations/route_animation_flags.dart';
import '../app_cubit.dart';

class LogoutHandler {
  final AppCubit cubit;
  final LogoutUseCase logoutUseCase;
  CancelToken? requestCancelToken;
  bool forceAuthenticationAfterCurrentLogout = false;

  LogoutHandler(this.cubit, {required this.logoutUseCase});

  Future<String?> logout({bool forceAuthenticationOnFailure = false}) async {
    if (cubit.isClosed) {
      if (!forceAuthenticationOnFailure) return null;

      cubit.clearAppData();
      RouteAnimationFlagsManager.isLoginOrLogoutTransition = true;
      return AuthenticationRoutePaths.rememberMeScreen;
    }

    if (requestCancelToken != null) {
      if (!forceAuthenticationOnFailure) return null;

      forceAuthenticationAfterCurrentLogout = true;
      cubit.clearAppData();
      RouteAnimationFlagsManager.isLoginOrLogoutTransition = true;
      return AuthenticationRoutePaths.rememberMeScreen;
    }

    requestCancelToken = CancelToken();
    final Either<Failure, SessionLogoutResultEntity> logoutResult;
    try {
      logoutResult = await logoutUseCase.call(
        cancelToken: requestCancelToken!,
      );
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (cubit.isClosed) return null;

    if (logoutResult.isLeft()) {
      if (forceAuthenticationAfterCurrentLogout) {
        forceAuthenticationAfterCurrentLogout = false;
        return null;
      }

      if (forceAuthenticationOnFailure) {
        cubit.clearAppData();
        RouteAnimationFlagsManager.isLoginOrLogoutTransition = true;
        return AuthenticationRoutePaths.rememberMeScreen;
      }

      showToast(text: "Couldn't log out. Please try again.", state: ToastStates.error);
      return null;
    }

    final SessionLogoutResultEntity result = logoutResult.getOrElse(() => throw StateError('Expected a logout session result'));
    cubit.clearAppData();

    if (forceAuthenticationAfterCurrentLogout) {
      forceAuthenticationAfterCurrentLogout = false;
      return null;
    }

    RouteAnimationFlagsManager.isLoginOrLogoutTransition = true;

    return result.wasRememberMe
        ? AuthenticationRoutePaths.rememberMeScreen
        : AuthenticationRoutePaths.registerScreen;
  }

  void dispose() {
    requestCancelToken?.cancel();
    requestCancelToken = null;
  }
}
