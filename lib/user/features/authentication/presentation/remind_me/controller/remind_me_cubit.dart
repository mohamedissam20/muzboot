import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/refresh_token_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/remind_me/controller/remind_me_states.dart';

import '../../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../core/constants.dart';
import '../../../../../../shared/features/authentication/domain/use_cases/get_likes_use_case.dart';
import '../../../../../../shared/features/authentication/domain/use_cases/get_user_use_case.dart';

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

  Future<void> getUserData() async {
    if (Constants.user != null) {
      name = '${Constants.user!.firstname} ${Constants.user!.lastname}';
      image = Constants.user!.image;
      return;
    }

    emit(state.copyWith(startLoading: true));

    final refreshTokenResult = await Constants.secureStorageHelper.getData(
      key: Constants.secureStorageHelper.refreshTokenEndPoint,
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
      if (failure is UnauthorizedFailure) {
        return emit(FailureState(previousState: state));
      } else {
        this.failure = failure;
        return emit(state.copyWith(startLoading: false));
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
      this.failure = failure;
      return emit(state.copyWith(startLoading: false));
    }

    final userEntity = getUserResult.getOrElse(() => throw Exception());
    Constants.user = userEntity;

    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final getLikesResult = await getLikesUseCase.call(
      accessToken: resultEntity.accessToken,
      userId: userEntity.id!,
      cancelToken: getLikesCancelToken!,
    );

    if (getLikesResult.isLeft()) {
      final failure = getLikesResult.swap().getOrElse(() => throw Exception());
      showToast(text: failure.message, state: ToastStates.error);
      this.failure = failure;
      return emit(state.copyWith(startLoading: false));
    }

    final likes = getLikesResult.getOrElse(() => []);
    Constants.appCubit.emit(Constants.appCubit.state.copyWith(likes: likes));

    name = '${Constants.user!.firstname} ${Constants.user!.lastname}';
    image = Constants.user!.image;

    emit(state.copyWith(startLoading: false));
  }
}
