import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/refresh_token/domain/entity/refresh_token_result_entity.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../home_layout_cubit.dart';

class HomeLayoutHandler {
  final HomeLayoutCubit cubit;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserDataUseCase getUserDataUseCase;

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserDataCancelToken;

  HomeLayoutHandler(
    this.cubit, {
    required this.refreshTokenUseCase,
    required this.getUserDataUseCase,
  });

  Future<void> retry({required UserDataEntity? userData}) async {
    if (cubit.isClosed) return;

    if (userData != null) {
      await completeRetry(userData);
      return;
    }

    final bool isLoggedIn = AppConstants.cacheHelper.hasLoggedInSession;
    if (!isLoggedIn) {
      cubit.guestMode = true;
      try {
        await AppConstants.appCubit.setPresenceUserId(null);
      } catch (error, stackTrace) {
        final Failure failure = FailureMapper.fromObject(error, stackTrace);
        cubit.emit(
          cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
        );
        return;
      }
      if (cubit.isClosed) return;
      cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
      return;
    }

    if (cubit.state.loadingState is Loading) return;
    cubit.guestMode = false;
    cubit.emit(cubit.state.copyWith(loadingState: Loading()));

    final String? refreshToken = AppConstants.refreshToken;
    if (refreshToken == null || refreshToken.trim().isEmpty) {
      final Failure failure = SessionExpiredFailure(
        rawError: StateError('No refresh token is available for the session'),
        stackTrace: StackTrace.current,
      );
      emitFailure(failure);
      return;
    }

    final Either<Failure, RefreshTokenResultEntity> refreshResult =
        await refreshSession(refreshToken: refreshToken);
    if (cubit.isClosed) return;

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(
        () => throw StateError('Expected a refresh-token failure'),
      );
      cubit.userDataEntityToRetry ??= userData;
      emitFailure(failure);
      return;
    }

    final RefreshTokenResultEntity resultEntity = refreshResult.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );
    AppConstants.accessToken = resultEntity.accessToken;

    final Either<Failure, UserDataEntity> userDataResult = await loadUserData(
      resultEntity: resultEntity,
    );
    if (cubit.isClosed) return;

    if (userDataResult.isLeft()) {
      final Failure failure = userDataResult.swap().getOrElse(
        () => throw StateError('Expected account data loading failure'),
      );
      cubit.userDataEntityToRetry ??= userData;
      emitFailure(failure);
      return;
    }

    final UserDataEntity loadedUserData = userDataResult.getOrElse(
      () => throw StateError('Expected account data'),
    );
    await completeRetry(loadedUserData);
  }

  Future<Either<Failure, RefreshTokenResultEntity>> refreshSession({
    required String refreshToken,
  }) async {
    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    try {
      return await refreshTokenUseCase.call(
        refreshToken: refreshToken,
        cancelToken: refreshTokenCancelToken!,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    } finally {
      refreshTokenCancelToken?.cancel();
      refreshTokenCancelToken = null;
    }
  }

  Future<Either<Failure, UserDataEntity>> loadUserData({
    required RefreshTokenResultEntity resultEntity,
  }) async {
    getUserDataCancelToken?.cancel();
    getUserDataCancelToken = CancelToken();

    try {
      return await getUserDataUseCase.call(
        userId: resultEntity.userId,
        accessToken: resultEntity.accessToken,
        cancelToken: getUserDataCancelToken!,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    } finally {
      getUserDataCancelToken?.cancel();
      getUserDataCancelToken = null;
    }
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
    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = null;
    getUserDataCancelToken?.cancel();
    getUserDataCancelToken = null;
  }
}
