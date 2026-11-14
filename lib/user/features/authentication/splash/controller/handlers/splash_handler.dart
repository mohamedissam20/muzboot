import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/refresh_token/domain/entity/refresh_token_result_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/splash/controller/splash_states.dart';

import '../../../../../core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import '../splash_cubit.dart';

class SplashHandler {
  final SplashCubit cubit;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserDataUseCase getUserDataUseCase;

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserDataCancelToken;

  SplashHandler(
    this.cubit, {
    required this.refreshTokenUseCase,
    required this.getUserDataUseCase,
  });

  Future<void> startTheVideo() async {
    if (cubit.isClosed) return;
    cubit.emit(cubit.state.copyWith(startIndicator: true));

    final int milliseconds =
        AppConstants.splashVideoController.value.duration.inMilliseconds + 150;
    await Future.delayed(Duration(milliseconds: milliseconds));
    if (cubit.isClosed) return;
  }

  Future<void> navigateTo({
    required String route,
    UserDataEntity? userDataEntity,
  }) async {
    await startTheVideo();
    if (cubit.isClosed) return;
    cubit.emit(
      NavigateTo(
        previousState: cubit.state,
        route: route,
        extra: userDataEntity,
      ),
    );
  }

  Future<void> gettingData() async {
    if (cubit.isClosed) return;

    await Future.delayed(const Duration(seconds: 2));
    if (cubit.isClosed) return;

    final Either<Failure, dynamic> onBoardingResult = AppConstants.cacheHelper
        .getData(key: AppConstants.cacheHelper.onBoardingSkipKey);

    if (onBoardingResult.isLeft()) {
      await navigateTo(route: Routes.onBoardingScreen);
      return;
    }

    final bool isLoggedIn = AppConstants.cacheHelper.hasLoggedInSession;
    final bool wasRememberMe = AppConstants.cacheHelper.wasRememberMeEnabled;

    if (!isLoggedIn && !wasRememberMe) {
      await navigateTo(route: Routes.registerScreen);
      return;
    }

    final Either<Failure, String> refreshTokenResult = await AppConstants
        .secureStorageHelper
        .getData(key: AppConstants.secureStorageHelper.refreshTokenEndPoint);

    if (cubit.isClosed) return;

    if (refreshTokenResult.isLeft()) {
      final Failure failure = refreshTokenResult.swap().getOrElse(
        () => throw StateError('Expected a stored refresh-token failure'),
      );
      if (failure is CacheKeyNotFoundFailure) {
        final bool sessionLoggedOut = await clearInvalidSession();
        await navigateTo(
          route: sessionLoggedOut
              ? Routes.registerScreen
              : Routes.remindMeScreen,
        );
      } else {
        await navigateTo(route: Routes.remindMeScreen);
      }
      return;
    }

    final String refreshToken = refreshTokenResult.getOrElse(
      () => throw StateError('Expected a stored refresh token'),
    );
    if (refreshToken.trim().isEmpty) {
      final bool sessionLoggedOut = await clearInvalidSession();
      await navigateTo(
        route: sessionLoggedOut ? Routes.registerScreen : Routes.remindMeScreen,
      );
      return;
    }

    AppConstants.refreshToken = refreshToken;

    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    late final Either<Failure, RefreshTokenResultEntity> refreshResult;
    try {
      refreshResult = await refreshTokenUseCase.call(
        refreshToken: refreshToken,
        cancelToken: refreshTokenCancelToken!,
      );
    } catch (error, stackTrace) {
      refreshResult = Left(FailureMapper.fromObject(error, stackTrace));
    } finally {
      refreshTokenCancelToken?.cancel();
      refreshTokenCancelToken = null;
    }

    if (cubit.isClosed) return;

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(
        () => throw StateError('Expected a refresh-token failure'),
      );
      if (failure is AuthFailure) {
        final bool sessionLoggedOut = await clearInvalidSession();
        await navigateTo(
          route: sessionLoggedOut
              ? Routes.registerScreen
              : Routes.remindMeScreen,
        );
      } else {
        await navigateTo(route: Routes.remindMeScreen);
      }
      return;
    }

    final RefreshTokenResultEntity resultEntity = refreshResult.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );
    late final Either<Failure, Unit> refreshedTokenSaveResult;
    try {
      refreshedTokenSaveResult = await AppConstants.saveRefreshedToken(
        resultEntity.refreshToken,
      );
    } catch (error, stackTrace) {
      refreshedTokenSaveResult = Left(
        FailureMapper.fromObject(error, stackTrace),
      );
    }
    if (refreshedTokenSaveResult.isLeft()) {
      await navigateTo(route: Routes.remindMeScreen);
      return;
    }

    AppConstants.accessToken = resultEntity.accessToken;
    if (cubit.isClosed) return;

    getUserDataCancelToken?.cancel();
    getUserDataCancelToken = CancelToken();

    late final Either<Failure, UserDataEntity> userDataResult;
    try {
      userDataResult = await getUserDataUseCase.call(
        userId: resultEntity.userId,
        accessToken: resultEntity.accessToken,
        cancelToken: getUserDataCancelToken!,
      );
    } catch (error, stackTrace) {
      userDataResult = Left(FailureMapper.fromObject(error, stackTrace));
    } finally {
      getUserDataCancelToken?.cancel();
      getUserDataCancelToken = null;
    }

    if (cubit.isClosed) return;

    if (userDataResult.isLeft()) {
      final Failure failure = userDataResult.swap().getOrElse(
        () => throw StateError('Expected account data loading failure'),
      );
      await navigateAfterAccountDataFailure(failure);
      return;
    }

    final UserDataEntity userDataEntity = userDataResult.getOrElse(
      () => throw StateError('Expected account data'),
    );

    if (isLoggedIn) {
      await navigateTo(
        route: Routes.homeScreen,
        userDataEntity: userDataEntity,
      );
    } else {
      await navigateTo(
        route: Routes.remindMeScreen,
        userDataEntity: userDataEntity,
      );
    }
  }

  void dispose() {
    refreshTokenCancelToken?.cancel();
    getUserDataCancelToken?.cancel();
    getUserDataCancelToken = null;
  }

  Future<void> navigateAfterAccountDataFailure(Failure failure) async {
    if (cubit.isClosed) return;
    if (failure is AuthFailure || failure is NotFoundFailure) {
      final bool sessionLoggedOut = await clearInvalidSession();
      await navigateTo(
        route: sessionLoggedOut ? Routes.registerScreen : Routes.remindMeScreen,
      );
      return;
    }
    await navigateTo(route: Routes.remindMeScreen);
  }

  Future<bool> clearInvalidSession() async {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    Failure? cleanupFailure;
    final Either<Failure, Unit> tokenRemovalResult = await AppConstants
        .secureStorageHelper
        .removeData(key: AppConstants.secureStorageHelper.refreshTokenEndPoint);
    if (tokenRemovalResult.isLeft()) {
      cleanupFailure = tokenRemovalResult.swap().getOrElse(
        () => throw StateError('Expected an invalid-token cleanup failure'),
      );
    }

    final Either<Failure, Unit> sessionResult = await AppConstants.cacheHelper
        .saveData(key: AppConstants.cacheHelper.isLoggedIn, value: false);
    if (sessionResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected a session-marker cleanup failure'),
      );
    }

    final Either<Failure, Unit> rememberMeResult = await AppConstants
        .cacheHelper
        .saveData(key: AppConstants.cacheHelper.wasRememberMe, value: false);
    if (rememberMeResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = rememberMeResult.swap().getOrElse(
        () => throw StateError('Expected a Remember Me cleanup failure'),
      );
    }

    if (cleanupFailure != null) {
      showToast(
        text: 'Could not clear the saved login: ${cleanupFailure.message}',
        state: ToastStates.warning,
      );
    }

    return sessionResult.isRight();
  }
}
