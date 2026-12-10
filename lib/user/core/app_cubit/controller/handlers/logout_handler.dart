import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/logout_use_case.dart';

import '../../../router/animations/live_animation_navigation_flags.dart';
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

    LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.prepareForStartingAnimation();

    return result.wasRememberMe ? Routes.rememberMeScreen : Routes.registerScreen;
  }

  void dispose() {
    requestCancelToken?.cancel();
    requestCancelToken = null;
  }
}
