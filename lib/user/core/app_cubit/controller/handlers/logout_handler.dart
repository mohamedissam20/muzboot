import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../app_cubit.dart';

class LogoutHandler {
  final AppCubit cubit;

  LogoutHandler(this.cubit);

  Future<String?> logout() async {
    final bool wasRememberMe = AppConstants.cacheHelper.wasRememberMeEnabled;

    final Either<Failure, Unit> sessionResult = await AppConstants.cacheHelper
        .saveData(key: AppConstants.cacheHelper.isLoggedIn, value: false);

    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected a logout session-marker failure'),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return null;
    }

    Failure? refreshTokenRemovalFailure;
    if (!wasRememberMe) {
      final Either<Failure, Unit> refreshTokenResult = await AppConstants
          .secureStorageHelper
          .removeData(
            key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
          );

      if (refreshTokenResult.isLeft()) {
        refreshTokenRemovalFailure = refreshTokenResult.swap().getOrElse(
          () => throw StateError('Expected a logout refresh-token failure'),
        );
      }
    }

    cubit.clearAppData();

    if (refreshTokenRemovalFailure != null) {
      showToast(
        text:
            'You are logged out, but the saved refresh token could not be removed: ${refreshTokenRemovalFailure.message}',
        state: ToastStates.warning,
      );
    }

    return wasRememberMe ? Routes.remindMeScreen : Routes.registerScreen;
  }
}
