import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/logout_session_use_case.dart';

import '../app_cubit.dart';

class LogoutHandler {
  final AppCubit cubit;
  final LogoutSessionUseCase logoutSessionUseCase;

  LogoutHandler(this.cubit, {required this.logoutSessionUseCase});

  Future<String?> logout() async {
    final Either<Failure, SessionLogoutResultEntity> logoutResult =
        await logoutSessionUseCase.call();

    if (logoutResult.isLeft()) {
      final Failure failure = logoutResult.swap().getOrElse(
        () => throw StateError('Expected a logout session failure'),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return null;
    }

    final SessionLogoutResultEntity result = logoutResult.getOrElse(
      () => throw StateError('Expected a logout session result'),
    );
    cubit.clearAppData();

    if (result.refreshTokenRemovalFailure != null) {
      showToast(
        text:
            'You are logged out, but the saved refresh token could not be removed: ${result.refreshTokenRemovalFailure!.message}',
        state: ToastStates.warning,
      );
    }

    return result.wasRememberMe
        ? Routes.rememberMeScreen
        : Routes.registerScreen;
  }
}
