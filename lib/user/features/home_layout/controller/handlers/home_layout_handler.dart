import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/services/user_presence_manager.dart';

import '../home_layout_cubit.dart';

class HomeLayoutHandler {
  final HomeLayoutCubit _cubit;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final UserPresenceManager presenceManager;

  HomeLayoutHandler(
    this._cubit, {
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.presenceManager,
  });

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  Future<void> retry({required UserDataEntity? userData}) async {
    if (_cubit.isClosed) return;

    if (userData != null) {
      AppConstants.user = userData.userEntity;
      await presenceManager.setUserId(userData.userEntity.id);
      AppConstants.appCubit.emit(
        AppConstants.appCubit.state.copyWith(
          image: userData.userEntity.image,
          firstName: userData.userEntity.firstname,
          lastName: userData.userEntity.lastname,
          writtenLocation: userData.userEntity.writtenLocation,
          likes: userData.likes,
        ),
      );
      return;
    }

    final isLoggedInResult = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.isLoggedIn,
    );

    final bool isLoggedIn = isLoggedInResult.fold((_) => false, (_) => true);

    if (!isLoggedIn) {
      await presenceManager.setUserId(null);
      _cubit.guestMode = true;
      _cubit.emit(_cubit.state.copyWith(loadingState: SuccessfulLoading()));
      return;
    }

    _cubit.guestMode = false;
    _cubit.emit(_cubit.state.copyWith(loadingState: Loading()));

    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final refreshResult = await refreshTokenUseCase.call(
      refreshToken: AppConstants.refreshToken!,
      cancelToken: refreshTokenCancelToken!,
    );

    if (_cubit.isClosed) return;

    if (refreshResult.isLeft()) {
      _cubit.userDataEntityToRetry ??= userData;
      final failure = refreshResult.swap().getOrElse(() => throw Exception());
      _cubit.emit(
        _cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
      );
      return;
    }

    final resultEntity = refreshResult.getOrElse(() => throw Exception());
    AppConstants.accessToken = resultEntity.accessToken;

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
      _cubit.emit(
        _cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
      );
      return;
    }

    final userEntity = getUserResult.getOrElse(() => throw Exception());
    AppConstants.user = userEntity;
    await presenceManager.setUserId(userEntity.id);

    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final getLikesResult = await getLikesUseCase.call(
      accessToken: resultEntity.accessToken,
      userId: userEntity.id!,
      cancelToken: getLikesCancelToken!,
    );

    if (_cubit.isClosed) return;

    if (getLikesResult.isLeft()) {
      final failure = getLikesResult.swap().getOrElse(() => throw Exception());
      _cubit.emit(
        _cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
      );
      return;
    }

    final likes = getLikesResult.getOrElse(() => []);
    AppConstants.appCubit.emit(
      AppConstants.appCubit.state.copyWith(
        likes: likes,
        image: AppConstants.user!.image,
        firstName: AppConstants.user!.firstname,
        lastName: AppConstants.user!.lastname,
        writtenLocation: AppConstants.user!.writtenLocation,
      ),
    );

    _cubit.emit(_cubit.state.copyWith(loadingState: SuccessfulLoading()));
  }

  void dispose() {
    refreshTokenCancelToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
  }
}
