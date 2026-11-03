import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_states.dart';

import '../../../../../core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import '../remind_me_cubit.dart';

class RemoveSavedAccountResult {
  final bool savedAccountRemoved;
  final Failure? savedAccountRemovalFailure;
  final Failure? sessionCleanupFailure;

  const RemoveSavedAccountResult({
    required this.savedAccountRemoved,
    this.savedAccountRemovalFailure,
    this.sessionCleanupFailure,
  });
}

class RemindMeHandler {
  final RemindMeCubit _cubit;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  RemindMeHandler(
    this._cubit, {
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    CacheHelper? cacheHelper,
    SecureStorageHelper? secureStorageHelper,
  }) : cacheHelper = cacheHelper ?? AppConstants.cacheHelper,
       secureStorageHelper =
           secureStorageHelper ?? AppConstants.secureStorageHelper;

  Future<void> getUserData({required UserDataEntity? userData}) async {
    if (_cubit.isClosed) return;

    if (userData != null) {
      _cubit.name =
          '${userData.userEntity.firstname} ${userData.userEntity.lastname}';
      _cubit.image = userData.userEntity.image;
      _cubit.navigationUserDataEntity = userData;
      return;
    }

    if (_cubit.state.startLoading) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

    try {
      final refreshTokenResult = await secureStorageHelper.getData(
        key: secureStorageHelper.refreshTokenEndPoint,
      );

      if (_cubit.isClosed) return;

      if (refreshTokenResult.isLeft()) {
        final failure = refreshTokenResult.swap().getOrElse(
          () => throw Exception(),
        );
        _emitFailure(
          failure,
          shouldGoToLogin: failure is CacheKeyNotFoundFailure,
        );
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
        _emitFailure(failure, shouldGoToLogin: failure is AuthFailure);
        return;
      }

      final resultEntity = refreshResult.getOrElse(() => throw Exception());
      AppConstants.accessToken = resultEntity.accessToken;
      await _updateStoredRefreshToken(resultEntity.refreshToken);
      if (_cubit.isClosed) return;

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
        _emitFailure(failure, shouldGoToLogin: failure is AuthFailure);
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
        final failure = getLikesResult.swap().getOrElse(
          () => throw Exception(),
        );
        if (failure is AuthFailure) await _clearInvalidSession();
        _emitFailure(failure, shouldGoToLogin: failure is AuthFailure);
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
    } catch (error, stackTrace) {
      _emitFailure(
        FailureMapper.fromObject(error, stackTrace),
        shouldGoToLogin: false,
      );
    }
  }

  void dispose() {
    refreshTokenCancelToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
  }

  Future<RemoveSavedAccountResult> removeSavedAccount() async {
    final tokenResult = await secureStorageHelper.removeData(
      key: secureStorageHelper.refreshTokenEndPoint,
    );
    final Failure? tokenFailure = tokenResult.fold(
      (failure) => failure,
      (_) => null,
    );
    if (tokenFailure != null) {
      return RemoveSavedAccountResult(
        savedAccountRemoved: false,
        savedAccountRemovalFailure: tokenFailure,
      );
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    final sessionResult = await cacheHelper.removeData(
      key: cacheHelper.isLoggedIn,
    );
    return RemoveSavedAccountResult(
      savedAccountRemoved: true,
      sessionCleanupFailure: sessionResult.fold(
        (failure) => failure,
        (_) => null,
      ),
    );
  }

  void _emitFailure(Failure failure, {required bool shouldGoToLogin}) {
    if (_cubit.isClosed) return;
    _cubit.emit(
      FailureState(failure: failure, shouldGoToLogin: shouldGoToLogin),
    );
  }

  Future<void> _updateStoredRefreshToken(String? refreshToken) async {
    if (refreshToken == null || refreshToken.isEmpty) return;

    AppConstants.refreshToken = refreshToken;
    final containsResult = await secureStorageHelper.containsKey(
      key: secureStorageHelper.refreshTokenEndPoint,
    );
    final Failure? persistenceFailure = await containsResult
        .fold<Future<Failure?>>((failure) async => failure, (
          bool isStored,
        ) async {
          if (!isStored) return null;
          final saveResult = await secureStorageHelper.saveData(
            key: secureStorageHelper.refreshTokenEndPoint,
            value: refreshToken,
          );
          return saveResult.fold<Failure?>((failure) => failure, (_) => null);
        });

    if (persistenceFailure != null) {
      showToast(
        text:
            'The refreshed login could not be saved. You may need to log in again next time.',
        state: ToastStates.warning,
      );
    }
  }

  Future<void> _clearInvalidSession() async {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    final refreshTokenResult = await secureStorageHelper.removeData(
      key: secureStorageHelper.refreshTokenEndPoint,
    );
    final loggedInResult = await cacheHelper.removeData(
      key: cacheHelper.isLoggedIn,
    );

    final cleanupFailure = refreshTokenResult.fold<Failure?>(
      (failure) => failure,
      (_) => loggedInResult.fold<Failure?>((failure) => failure, (_) => null),
    );
    if (cleanupFailure != null) {
      showToast(
        text: 'Could not clear the saved login: ${cleanupFailure.message}',
        state: ToastStates.warning,
      );
    }
  }
}
