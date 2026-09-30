import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_states.dart';

import '../../../../core/failures/network_failures/network_failures.dart';
import '../../../../core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import '../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';

class RemindMeCubit extends Cubit<RemindMeStates> {
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  RemindMeCubit({
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
  }) : super(RemindMeStates.initial());

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  @override
  Future<void> close() {
    refreshTokenCancelToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
    return super.close();
  }

  @override
  void emit(RemindMeStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  String? name;
  String? image;
  GlobalKey<FormState> key = GlobalKey<FormState>();

  Failure? failure;

  UserDataEntity? navigationUserDataEntity;

  Future<void> getUserData({required UserDataEntity? userData}) async {
    if (userData != null) {
      name = '${userData.userEntity.firstname} ${userData.userEntity.lastname}';
      image = userData.userEntity.image;
      navigationUserDataEntity = userData;
      return;
    }

    emit(state.copyWith(startLoading: true));

    final refreshTokenResult = await AppConstants.secureStorageHelper.getData(
      key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
    );

    if (refreshTokenResult.isLeft()) {
      final failure = refreshTokenResult.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return emit(FailureState(previousState: state));
    }

    final refreshToken = refreshTokenResult.getOrElse(() => '');
    AppConstants.refreshToken = refreshToken;

    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final refreshResult = await refreshTokenUseCase.call(
      refreshToken: refreshToken,
      cancelToken: refreshTokenCancelToken!,
    );

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      if (failure is NetworkFailure) {
        this.failure = failure;
        return emit(state.copyWith(startLoading: false));
      } else {
        return emit(FailureState(previousState: state));
      }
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

    if (getUserResult.isLeft()) {
      final failure = getUserResult.swap().getOrElse(() => throw Exception());
      showToast(text: failure.message, state: ToastStates.error);
      if (failure is NetworkFailure) {
        this.failure = failure;
        return emit(state.copyWith(startLoading: false));
      }
      else{
        return emit(FailureState(previousState: state));
      }
    }

    final userEntity = getUserResult.getOrElse(() => throw Exception());

    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final getLikesResult = await getLikesUseCase.call(
      userId: resultEntity.userId,
      accessToken: resultEntity.accessToken,
      cancelToken: getLikesCancelToken!,
    );

    if (getLikesResult.isLeft()) {
      final failure = getLikesResult.swap().getOrElse(() => throw Exception());
      showToast(text: failure.message, state: ToastStates.error);
      if (failure is NetworkFailure) {
        this.failure = failure;
        return emit(state.copyWith(startLoading: false));
      }
      else{
        return emit(FailureState(previousState: state));
      }
    }

    final likes = getLikesResult.getOrElse(() => []);

    name = '${userEntity.firstname} ${userEntity.lastname}';
    image = userEntity.image;

    navigationUserDataEntity = UserDataEntity(userEntity: userEntity, likes: likes);
    emit(state.copyWith(startLoading: false));
  }
}
