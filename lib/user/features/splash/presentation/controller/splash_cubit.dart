import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/splash/presentation/controller/splash_states.dart';
import '../../../../../shared/app_constants.dart';
import '../../../../../shared/features/authentication/domain/use_cases/get_likes_use_case.dart';
import '../../../../../shared/features/authentication/domain/use_cases/get_user_use_case.dart';
import '../../../../../shared/features/authentication/domain/use_cases/refresh_token_use_case.dart';
import '../../../../core/constants.dart';
import '../../../../../shared/failures/dio_failures.dart';
import '../../../../core/routes.dart';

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
    final onBoardingResult = Constants.cacheHelper.getData(
      key: Constants.cacheHelper.onBoardingSkipKey,
    );

    if (onBoardingResult.isLeft()) {
      print("fail to get onBoardingSkipKey");
      emit(
        NavigateTo(
          previousState: state,
          route: Routes.onBoardingScreen,
        ),
      );
      return;
    }

    /// 2️⃣ Get cached refresh token
    final refreshTokenResult = await Constants.secureStorageHelper.getData(key: Constants.secureStorageHelper.refreshTokenEndPoint,);

    if (refreshTokenResult.isLeft()) {
      print("fail to get refresh token");
      emit(
        NavigateTo(
          previousState: state,
          route: Routes.registerScreen,
        ),
      );
      return;
    }

    final refreshToken = refreshTokenResult.getOrElse(() => '');
    AppConstants.refreshToken = refreshToken;

    final isLoggedInResult = Constants.cacheHelper.getData(key: Constants.cacheHelper.isLoggedIn);

    final bool isLoggedIn = isLoggedInResult.fold(
      (_)=> false,
      (_)=> true,
    );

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

      if (failure is UnauthorizedFailure) {
        print("Unauthorized refresh token");
        emit(
          NavigateTo(
            previousState: state,
            route: Routes.registerScreen,
          ),
        );
      } else {
        print("fail to refresh token");
        if(isLoggedIn){
          emit(
            NavigateTo(
              previousState: state,
              route: Routes.homeScreen,
            ),
          );
        }
        else{
          emit(
            NavigateTo(
              previousState: state,
              route: Routes.remindMeScreen,
            ),
          );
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
      if(isLoggedIn){
        emit(
          NavigateTo(
            previousState: state,
            route: Routes.homeScreen,
          ),
        );
      }
      else{
        emit(
          NavigateTo(
            previousState: state,
            route: Routes.remindMeScreen,
          ),
        );
      }
      return;
    }

    final userEntity = getUserResult.getOrElse(() => throw Exception());
    Constants.user = userEntity;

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
      if(isLoggedIn){
        emit(
          NavigateTo(
            previousState: state,
            route: Routes.homeScreen,
          ),
        );
      }
      else{
        emit(
          NavigateTo(
            previousState: state,
            route: Routes.remindMeScreen,
          ),
        );
      }
      return;
    }

    final likes = getLikesResult.getOrElse(() => []);
    Constants.appCubit.emit(
      Constants.appCubit.state.copyWith(likes: likes),
    );

    /// 8️⃣ Navigate Home

    if (isLoggedIn)
    {
      emit(
        NavigateTo(
          previousState: state,
          route: Routes.homeScreen,
        ),
      );
    }
    else
    {
      emit(
        NavigateTo(
          previousState: state,
          route: Routes.remindMeScreen,
        ),
      );
    }
  }
}