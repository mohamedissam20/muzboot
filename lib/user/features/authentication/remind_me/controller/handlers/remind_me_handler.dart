import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_states.dart';

import '../../../../../core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import '../remind_me_cubit.dart';

class RemindMeHandler {
  final RemindMeCubit _cubit;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  RemindMeHandler(
    this._cubit, {
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
  });

  Future<void> getUserData({required UserDataEntity? userData}) async {
    if (_cubit.isClosed) return;

    if (userData != null) {
      _cubit.name = '${userData.userEntity.firstname} ${userData.userEntity.lastname}';
      _cubit.image = userData.userEntity.image;
      _cubit.navigationUserDataEntity = userData;
      return;
    }

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

    final refreshTokenResult = await AppConstants.secureStorageHelper.getData(
      key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
    );

    if (_cubit.isClosed) return;

    if (refreshTokenResult.isLeft()) {
      final failure = refreshTokenResult.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      _cubit.emit(FailureState(previousState: _cubit.state));
      return;
    }

    final refreshToken = refreshTokenResult.getOrElse(() => '');
    AppConstants.refreshToken = refreshToken;

    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final refreshResult = await refreshTokenUseCase.call(
      refreshToken: refreshToken,
      cancelToken: refreshTokenCancelToken!,
    );

    if (_cubit.isClosed) return;

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(
        () => throw Exception(),
      );
      if (failure is AuthFailure) await _clearInvalidSession();
      showToast(text: failure.message, state: ToastStates.error);
      _cubit.emit(FailureState(previousState: _cubit.state));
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
      showToast(text: failure.message, state: ToastStates.error);
      _cubit.emit(FailureState(previousState: _cubit.state));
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
      showToast(text: failure.message, state: ToastStates.error);
      _cubit.emit(FailureState(previousState: _cubit.state));
      return;
    }

    final likes = getLikesResult.getOrElse(() => []);

    _cubit.name = '${userEntity.firstname} ${userEntity.lastname}';
    _cubit.image = userEntity.image;
    _cubit.navigationUserDataEntity = UserDataEntity(
      userEntity: userEntity,
      likes: likes,
    );
    _cubit.emit(_cubit.state.copyWith(startLoading: false));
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
