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

  LogoutHandler(this.cubit, {required this.logoutUseCase});

  Future<String?> logout() async {
    if (cubit.isClosed || requestCancelToken != null) return null;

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
      final Failure failure = logoutResult.swap().getOrElse(() => throw StateError('Expected a logout session failure'));
      showToast(text: failure.message, state: ToastStates.error);
      return null;
    }

    final SessionLogoutResultEntity result = logoutResult.getOrElse(() => throw StateError('Expected a logout session result'));
    cubit.clearAppData();

    if (result.sessionCleanupFailure != null) {
      showToast(text: 'You are logged out, but session cleanup was incomplete: ${result.sessionCleanupFailure!.message}', state: ToastStates.warning);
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
