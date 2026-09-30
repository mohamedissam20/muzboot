import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import 'package:shopping/user/features/authentication/splash/controller/splash_states.dart';

import '../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';

class SplashCubit extends Cubit<SplashStates> {
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  SplashCubit({
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
  }) : super(SplashStates.initial());

  bool performTheAnimation = true;
  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;


  @override
  void emit(SplashStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    refreshTokenCancelToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
    return super.close();
  }

  Future<void> startTheVideo()async{
    emit(state.copyWith(startIndicator: true));
    final int milliseconds = AppConstants.splashVideoController.value.duration.inMilliseconds + 150;
    await Future.delayed(Duration(milliseconds: milliseconds));
  }

  Future<void> gettingData() async {
    await Future.delayed(const Duration(seconds: 2));
    /// 1️⃣ Check onboarding skip
    final onBoardingResult = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.onBoardingSkipKey,
    );

    if (onBoardingResult.isLeft()) {
      await startTheVideo();
      print("fail to get onBoardingSkipKey");
      emit(NavigateTo(previousState: state, route: Routes.onBoardingScreen));
      return;
    }

    /// 2️⃣ Get cached refresh token
    final refreshTokenResult = await AppConstants.secureStorageHelper.getData(
      key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
    );

    if (refreshTokenResult.isLeft()) {
      await startTheVideo();
      print("fail to get refresh token");
      emit(NavigateTo(previousState: state, route: Routes.registerScreen));
      return;
    }

    final refreshToken = refreshTokenResult.getOrElse(() => '');
    AppConstants.refreshToken = refreshToken;

    final isLoggedInResult = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.isLoggedIn,
    );

    final bool isLoggedIn = isLoggedInResult.fold((_) => false, (_) => true);

    /// 3️⃣ Refresh token API
    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final refreshResult = await refreshTokenUseCase.call(
      refreshToken: refreshToken,
      cancelToken: refreshTokenCancelToken!,
    );

    if (refreshResult.isLeft()) {
      await startTheVideo();
      final failure = refreshResult.swap().getOrElse(() => throw Exception());
      if (failure is UserDisabledFailure || failure is UserNotFoundFailure) {
        print("Unauthorized refresh token");
        emit(NavigateTo(previousState: state, route: Routes.registerScreen));
      } else {
        print("fail to refresh token");
        if (isLoggedIn) {
          emit(NavigateTo(previousState: state, route: Routes.homeScreen));
        } else {
          emit(NavigateTo(previousState: state, route: Routes.remindMeScreen));
        }
      }
      return;
    }

    /// 5️⃣ Success refresh token
    final resultEntity = refreshResult.getOrElse(() => throw Exception());
    AppConstants.accessToken = resultEntity.accessToken;

    /// =========================================================
    /// 6️⃣ Get User
    /// =========================================================

    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();

    final getUserResult = await getUserUseCase.call(
      userId: resultEntity.userId,
      accessToken: resultEntity.accessToken,
      cancelToken: getUserCancelToken!,
    );

    if (getUserResult.isLeft()) {
      await startTheVideo();
      final failure = getUserResult.swap().getOrElse(() => throw Exception());
      print("failed to get user ${failure.message}");
      if (isLoggedIn) {
        emit(NavigateTo(previousState: state, route: Routes.homeScreen));
      } else {
        emit(NavigateTo(previousState: state, route: Routes.remindMeScreen));
      }
      return;
    }

    final userEntity = getUserResult.getOrElse(() => throw Exception());

    /// =========================================================
    /// 7️⃣ Get Likes
    /// =========================================================
    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final getLikesResult = await getLikesUseCase.call(
      userId: resultEntity.userId,
      accessToken: resultEntity.accessToken,
      cancelToken: getLikesCancelToken!,
    );

    if (getLikesResult.isLeft()) {
      await startTheVideo();
      final failure = getLikesResult.swap().getOrElse(() => throw Exception());
      print("failed to get likes ${failure.message}");
      if (isLoggedIn) {
        emit(NavigateTo(previousState: state, route: Routes.homeScreen));
      } else {
        emit(NavigateTo(previousState: state, route: Routes.remindMeScreen));
      }
      return;
    }

    await startTheVideo();

    final likes = getLikesResult.getOrElse(() => []);

    final UserDataEntity userDataEntity = UserDataEntity(
      userEntity: userEntity,
      likes: likes,
    );

    /// 8️⃣ Navigate Home
    if (isLoggedIn) {
      emit(NavigateTo(previousState: state, route: Routes.homeScreen,extra: userDataEntity));
    } else {
      emit(NavigateTo(previousState: state, route: Routes.remindMeScreen,extra: userDataEntity));
    }
  }
}
