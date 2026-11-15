import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/home_layout/domain/use_cases/load_home_layout_user_data_use_case.dart';

import '../home_layout_cubit.dart';

class HomeLayoutHandler {
  final HomeLayoutCubit cubit;
  final LoadHomeLayoutUserDataUseCase loadHomeLayoutUserDataUseCase;

  CancelToken? retryCancelToken;

  HomeLayoutHandler(this.cubit, {required this.loadHomeLayoutUserDataUseCase});

  Future<void> retry({required UserDataEntity? userData}) async {
    if (cubit.isClosed) return;

    if (userData != null) {
      await completeRetry(userData);
      return;
    }

    if (cubit.state.loadingState is Loading) return;
    cubit.guestMode = false;
    cubit.emit(cubit.state.copyWith(loadingState: Loading()));

    retryCancelToken?.cancel();
    retryCancelToken = CancelToken();
    final Either<Failure, UserDataEntity?> userDataResult;
    try {
      userDataResult = await loadHomeLayoutUserDataUseCase.call(
        cancelToken: retryCancelToken!,
      );
    } finally {
      retryCancelToken?.cancel();
      retryCancelToken = null;
    }

    if (cubit.isClosed) return;
    if (userDataResult.isLeft()) {
      final Failure failure = userDataResult.swap().getOrElse(
        () => throw StateError('Expected account loading failure'),
      );
      cubit.userDataEntityToRetry ??= userData;
      emitFailure(failure);
      return;
    }

    final UserDataEntity? loadedUserData = userDataResult.getOrElse(() => null);
    if (loadedUserData == null) {
      cubit.guestMode = true;
      try {
        await AppConstants.appCubit.setPresenceUserId(null);
      } catch (error, stackTrace) {
        emitFailure(FailureMapper.fromObject(error, stackTrace));
        return;
      }
      if (cubit.isClosed) return;
      cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
      return;
    }

    await completeRetry(loadedUserData);
  }

  Future<void> completeRetry(UserDataEntity userData) async {
    if (cubit.isClosed) return;
    cubit.guestMode = false;
    AppConstants.user = userData.userEntity;

    try {
      await AppConstants.appCubit.setPresenceUserId(userData.userEntity.id);
    } catch (error, stackTrace) {
      emitFailure(FailureMapper.fromObject(error, stackTrace));
      return;
    }
    if (cubit.isClosed) return;

    AppConstants.appCubit.emit(
      AppConstants.appCubit.state.copyWith(
        likes: userData.likes,
        image: userData.userEntity.image,
        firstName: userData.userEntity.firstname,
        lastName: userData.userEntity.lastname,
        writtenLocation: userData.userEntity.writtenLocation,
      ),
    );
    cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
  }

  void emitFailure(Failure failure) {
    if (cubit.isClosed) return;
    cubit.emit(
      cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
    );
  }

  void dispose() {
    retryCancelToken?.cancel();
    retryCancelToken = null;
  }
}
