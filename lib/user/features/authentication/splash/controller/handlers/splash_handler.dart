import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/splash/controller/splash_states.dart';

import '../../../../../core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import '../splash_cubit.dart';

class SplashHandler {
  final SplashCubit _cubit;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  SplashHandler(
    this._cubit, {
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
  });

  Future<void> startTheVideo() async {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(startIndicator: true));

    final int milliseconds =
        AppConstants.splashVideoController.value.duration.inMilliseconds + 150;
    await Future.delayed(Duration(milliseconds: milliseconds));
    if (_cubit.isClosed) return;
  }

  Future<void> gettingData() async {
    if (_cubit.isClosed) return;

    await Future.delayed(const Duration(seconds: 2));
    if (_cubit.isClosed) return;

    final onBoardingResult = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.onBoardingSkipKey,
    );

    if (onBoardingResult.isLeft()) {
      await startTheVideo();
      if (_cubit.isClosed) return;
      _cubit.emit(
        NavigateTo(previousState: _cubit.state, route: Routes.onBoardingScreen),
      );
      return;
    }

    final refreshTokenResult = await AppConstants.secureStorageHelper.getData(
      key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
    );

    if (_cubit.isClosed) return;

    if (refreshTokenResult.isLeft()) {
      await startTheVideo();
      if (_cubit.isClosed) return;
      _cubit.emit(
        NavigateTo(previousState: _cubit.state, route: Routes.registerScreen),
      );
      return;
    }

    final refreshToken = refreshTokenResult.getOrElse(() => '');
    AppConstants.refreshToken = refreshToken;

    final bool isLoggedIn = AppConstants.cacheHelper.hasLoggedInSession;

    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final refreshResult = await refreshTokenUseCase.call(
      refreshToken: refreshToken,
      cancelToken: refreshTokenCancelToken!,
    );

    if (_cubit.isClosed) return;

    if (refreshResult.isLeft()) {
      final failure = refreshResult.swap().getOrElse(() => throw Exception());
      if (failure is AuthFailure) await _clearInvalidSession();
      await startTheVideo();
      if (_cubit.isClosed) return;
      if (!isLoggedIn && failure is! AuthFailure) {
        _cubit.emit(
          NavigateTo(previousState: _cubit.state, route: Routes.remindMeScreen),
        );
      } else {
        _cubit.emit(
          NavigateTo(previousState: _cubit.state, route: Routes.registerScreen),
        );
      }
      return;
    }

    final resultEntity = refreshResult.getOrElse(() => throw Exception());
    AppConstants.accessToken = resultEntity.accessToken;
    await AppConstants.updateRefreshTokenIfStored(resultEntity.refreshToken);

    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();

    final getUserResult = await getUserUseCase.call(
      userId: resultEntity.userId,
      accessToken: resultEntity.accessToken,
      cancelToken: getUserCancelToken!,
    );

    if (_cubit.isClosed) return;

    if (getUserResult.isLeft()) {
      final failure = getUserResult.swap().getOrElse(() => throw Exception());
      if (failure is AuthFailure) await _clearInvalidSession();
      await startTheVideo();
      if (_cubit.isClosed) return;
      if (!isLoggedIn && failure is! AuthFailure) {
        _cubit.emit(
          NavigateTo(previousState: _cubit.state, route: Routes.remindMeScreen),
        );
      } else {
        _cubit.emit(
          NavigateTo(previousState: _cubit.state, route: Routes.registerScreen),
        );
      }
      return;
    }

    final userEntity = getUserResult.getOrElse(() => throw Exception());

    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final getLikesResult = await getLikesUseCase.call(
      userId: resultEntity.userId,
      accessToken: resultEntity.accessToken,
      cancelToken: getLikesCancelToken!,
    );

    if (_cubit.isClosed) return;

    if (getLikesResult.isLeft()) {
      final failure = getLikesResult.swap().getOrElse(() => throw Exception());
      if (failure is AuthFailure) await _clearInvalidSession();
      await startTheVideo();
      if (_cubit.isClosed) return;
      if (!isLoggedIn && failure is! AuthFailure) {
        _cubit.emit(
          NavigateTo(previousState: _cubit.state, route: Routes.remindMeScreen),
        );
      } else {
        _cubit.emit(
          NavigateTo(previousState: _cubit.state, route: Routes.registerScreen),
        );
      }
      return;
    }

    await startTheVideo();
    if (_cubit.isClosed) return;

    final likes = getLikesResult.getOrElse(() => []);
    final UserDataEntity userDataEntity = UserDataEntity(
      userEntity: userEntity,
      likes: likes,
    );

    if (isLoggedIn) {
      _cubit.emit(
        NavigateTo(
          previousState: _cubit.state,
          route: Routes.homeScreen,
          extra: userDataEntity,
        ),
      );
    } else {
      _cubit.emit(
        NavigateTo(
          previousState: _cubit.state,
          route: Routes.remindMeScreen,
          extra: userDataEntity,
        ),
      );
    }
  }

  void dispose() {
    refreshTokenCancelToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
  }

  Future<void> _clearInvalidSession() async {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    await AppConstants.secureStorageHelper.removeData(
      key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
    );
    await AppConstants.cacheHelper.removeData(
      key: AppConstants.cacheHelper.isLoggedIn,
    );
  }
}
