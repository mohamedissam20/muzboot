import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/firebase_failures/firebase_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/use_cases/refresh_token_use_case.dart';
import 'package:shopping/user/features/splash/controller/splash_states.dart';

import '../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';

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

  Future<void> gettingData() async {
    await Future.delayed(const Duration(seconds: 3));

    /// 1️⃣ Check onboarding skip
    final onBoardingResult = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.onBoardingSkipKey,
    );

    if (onBoardingResult.isLeft()) {
      print("fail to get onBoardingSkipKey");
      emit(NavigateTo(previousState: state, route: Routes.onBoardingScreen));
      return;
    }

    /// 2️⃣ Get cached refresh token
    final refreshTokenResult = await AppConstants.secureStorageHelper.getData(
      key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
    );

    if (refreshTokenResult.isLeft()) {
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

    /// 4️⃣ Start indicator
    emit(state.copyWith(startIndicator: true));

    final refreshResult = await refreshTokenUseCase.call(
      refreshToken: refreshToken,
      cancelToken: refreshTokenCancelToken!,
    );

    if (refreshResult.isLeft()) {
      final failure = refreshResult.swap().getOrElse(() => throw Exception());

      if (failure is StorageUnauthorizedFailure ||
          failure is UnauthorizedFailure) {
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
    AppConstants.user = userEntity;
    print("userEntity: $userEntity");

    /// =========================================================
    /// 7️⃣ Get Likes
    /// =========================================================
    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final getLikesResult = await getLikesUseCase.call(
      accessToken: resultEntity.accessToken,
      userId: userEntity.id!,
      cancelToken: getLikesCancelToken!,
    );

    if (getLikesResult.isLeft()) {
      final failure = getLikesResult.swap().getOrElse(() => throw Exception());
      print("failed to get likes ${failure.message}");
      if (isLoggedIn) {
        emit(NavigateTo(previousState: state, route: Routes.homeScreen));
      } else {
        emit(NavigateTo(previousState: state, route: Routes.remindMeScreen));
      }
      return;
    }

    final likes = getLikesResult.getOrElse(() => []);
    AppConstants.appCubit.emit(
      AppConstants.appCubit.state.copyWith(likes: likes),
    );

    /// 8️⃣ Navigate Home

    if (isLoggedIn) {
      emit(NavigateTo(previousState: state, route: Routes.homeScreen));
    } else {
      emit(NavigateTo(previousState: state, route: Routes.remindMeScreen));
    }
  }
}
