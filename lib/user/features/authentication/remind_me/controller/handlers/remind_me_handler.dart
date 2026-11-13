import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/refresh_token/domain/entity/refresh_token_result_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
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
  final RemindMeCubit cubit;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  RemindMeHandler(
    this.cubit, {
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    CacheHelper? cacheHelper,
    SecureStorageHelper? secureStorageHelper,
  }) : cacheHelper = cacheHelper ?? AppConstants.cacheHelper,
       secureStorageHelper =
           secureStorageHelper ?? AppConstants.secureStorageHelper;

  Future<void> getUserData({required UserDataEntity? userData}) async {
    if (cubit.isClosed) return;

    if (userData != null) {
      cubit.name =
          '${userData.userEntity.firstname} ${userData.userEntity.lastname}';
      cubit.image = userData.userEntity.image;
      cubit.navigationUserDataEntity = userData;
      return;
    }

    if (cubit.state.startLoading) return;

    cubit.emit(cubit.state.copyWith(startLoading: true));

    try {
      final Either<Failure, String> refreshTokenResult =
          await secureStorageHelper.getData(
            key: secureStorageHelper.refreshTokenEndPoint,
          );

      if (cubit.isClosed) return;

      if (refreshTokenResult.isLeft()) {
        final Failure failure = refreshTokenResult.swap().getOrElse(
          () => throw StateError('Expected a saved refresh-token failure'),
        );
        bool shouldGoToLogin =
            failure is CacheKeyNotFoundFailure || failure is AuthFailure;
        if (shouldGoToLogin) {
          shouldGoToLogin = await clearInvalidSession();
        }
        emitFailure(failure, shouldGoToLogin: shouldGoToLogin);
        return;
      }

      final String refreshToken = refreshTokenResult.getOrElse(
        () => throw StateError('Expected a saved refresh token'),
      );
      if (refreshToken.trim().isEmpty) {
        final Failure failure = SessionExpiredFailure(
          rawError: StateError('The saved refresh token is empty'),
          stackTrace: StackTrace.current,
        );
        final bool shouldGoToLogin = await clearInvalidSession();
        emitFailure(failure, shouldGoToLogin: shouldGoToLogin);
        return;
      }

      AppConstants.refreshToken = refreshToken;

      refreshTokenCancelToken?.cancel();
      refreshTokenCancelToken = CancelToken();
      final Either<Failure, RefreshTokenResultEntity> refreshResult;
      try {
        refreshResult = await refreshTokenUseCase.call(
          refreshToken: refreshToken,
          cancelToken: refreshTokenCancelToken!,
        );
      } finally {
        refreshTokenCancelToken?.cancel();
        refreshTokenCancelToken = null;
      }

      if (cubit.isClosed) return;

      if (refreshResult.isLeft()) {
        final Failure failure = refreshResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token failure'),
        );
        bool shouldGoToLogin = failure is AuthFailure;
        if (shouldGoToLogin) {
          shouldGoToLogin = await clearInvalidSession();
        }
        emitFailure(failure, shouldGoToLogin: shouldGoToLogin);
        return;
      }

      final RefreshTokenResultEntity resultEntity = refreshResult.getOrElse(
        () => throw StateError('Expected refreshed session data'),
      );
      final Either<Failure, Unit> refreshedTokenSaveResult =
          await AppConstants.saveRefreshedToken(
            resultEntity.refreshToken,
            storage: secureStorageHelper,
          );
      if (refreshedTokenSaveResult.isLeft()) {
        final Failure failure = refreshedTokenSaveResult.swap().getOrElse(
          () => throw StateError('Expected a refreshed-token save failure'),
        );
        emitFailure(failure, shouldGoToLogin: false);
        return;
      }

      AppConstants.accessToken = resultEntity.accessToken;

      getUserCancelToken?.cancel();
      getUserCancelToken = CancelToken();
      getLikesCancelToken?.cancel();
      getLikesCancelToken = CancelToken();

      final Future<UserEntity> userRequest = getUserUseCase
          .call(
            userId: resultEntity.userId,
            accessToken: resultEntity.accessToken,
            cancelToken: getUserCancelToken!,
          )
          .then<UserEntity>((Either<Failure, UserEntity> result) {
            if (result.isLeft()) {
              final Failure failure = result.swap().getOrElse(
                () => throw StateError('Expected a user-profile failure'),
              );
              getLikesCancelToken?.cancel();
              throw failure;
            }
            return result.getOrElse(
              () => throw StateError('Expected a user profile'),
            );
          });

      final Future<List<ProductAddressHeadersEntity>> likesRequest =
          getLikesUseCase
              .call(
                userId: resultEntity.userId,
                accessToken: resultEntity.accessToken,
                cancelToken: getLikesCancelToken!,
              )
              .then<List<ProductAddressHeadersEntity>>((
                Either<Failure, List<ProductAddressHeadersEntity>> result,
              ) {
                if (result.isLeft()) {
                  final Failure failure = result.swap().getOrElse(
                    () => throw StateError(
                      'Expected a favorites loading failure',
                    ),
                  );
                  getUserCancelToken?.cancel();
                  throw failure;
                }
                return result.getOrElse(
                  () => throw StateError('Expected favorite data'),
                );
              });

      final List<Object> getResults;
      try {
        getResults = await Future.wait<Object>(<Future<Object>>[
          userRequest,
          likesRequest,
        ], eagerError: true);
      } catch (error) {
        getUserCancelToken?.cancel();
        getLikesCancelToken?.cancel();
        rethrow;
      } finally {
        getUserCancelToken?.cancel();
        getUserCancelToken = null;
        getLikesCancelToken?.cancel();
        getLikesCancelToken = null;
      }

      if (cubit.isClosed) return;

      final UserEntity userEntity = getResults[0] as UserEntity;
      final List<ProductAddressHeadersEntity> likes =
          getResults[1] as List<ProductAddressHeadersEntity>;

      cubit.name = '${userEntity.firstname} ${userEntity.lastname}';
      cubit.image = userEntity.image;
      cubit.navigationUserDataEntity = UserDataEntity(
        userEntity: userEntity,
        likes: likes,
      );
      cubit.emit(cubit.state.copyWith(startLoading: false));
    } catch (error, stackTrace) {
      final Failure failure = error is Failure
          ? error
          : FailureMapper.fromObject(error, stackTrace);
      bool shouldGoToLogin = failure is AuthFailure;
      if (shouldGoToLogin) {
        shouldGoToLogin = await clearInvalidSession();
      }
      emitFailure(failure, shouldGoToLogin: shouldGoToLogin);
    }
  }

  Future<Either<Failure, Unit>> activateSavedAccount() {
    return cacheHelper.saveData(key: cacheHelper.isLoggedIn, value: true);
  }

  Future<Either<Failure, Unit>> prepareForAnotherAccount() async {
    final bool wasRememberMe = cacheHelper.wasRememberMeEnabled;

    final Either<Failure, Unit> sessionResult = await cacheHelper.saveData(
      key: cacheHelper.isLoggedIn,
      value: false,
    );
    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected a session-marker update failure'),
      );
      return Left(failure);
    }

    if (!wasRememberMe) {
      final Either<Failure, Unit> tokenRemovalResult = await secureStorageHelper
          .removeData(key: secureStorageHelper.refreshTokenEndPoint);
      if (tokenRemovalResult.isLeft()) {
        final Failure failure = tokenRemovalResult.swap().getOrElse(
          () => throw StateError('Expected a saved-token removal failure'),
        );
        return Left(failure);
      }
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    return const Right(unit);
  }

  Future<RemoveSavedAccountResult> removeSavedAccount() async {
    final Either<Failure, Unit> sessionResult = await cacheHelper.saveData(
      key: cacheHelper.isLoggedIn,
      value: false,
    );
    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected a session-marker cleanup failure'),
      );
      return RemoveSavedAccountResult(
        savedAccountRemoved: false,
        sessionCleanupFailure: failure,
      );
    }

    final Either<Failure, Unit> tokenRemovalResult = await secureStorageHelper
        .removeData(key: secureStorageHelper.refreshTokenEndPoint);
    if (tokenRemovalResult.isLeft()) {
      final Failure failure = tokenRemovalResult.swap().getOrElse(
        () => throw StateError('Expected a saved-token removal failure'),
      );
      return RemoveSavedAccountResult(
        savedAccountRemoved: false,
        savedAccountRemovalFailure: failure,
      );
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    Failure? sessionCleanupFailure;
    final Either<Failure, Unit> rememberMeResult = await cacheHelper.saveData(
      key: cacheHelper.wasRememberMe,
      value: false,
    );
    if (rememberMeResult.isLeft()) {
      sessionCleanupFailure = rememberMeResult.swap().getOrElse(
        () => throw StateError('Expected a Remember Me cleanup failure'),
      );
    }

    return RemoveSavedAccountResult(
      savedAccountRemoved: true,
      sessionCleanupFailure: sessionCleanupFailure,
    );
  }

  void emitFailure(Failure failure, {required bool shouldGoToLogin}) {
    if (cubit.isClosed) return;
    cubit.emit(
      FailureState(failure: failure, shouldGoToLogin: shouldGoToLogin),
    );
  }

  void dispose() {
    refreshTokenCancelToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
  }

  Future<bool> clearInvalidSession() async {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    Failure? cleanupFailure;
    final Either<Failure, Unit> tokenRemovalResult = await secureStorageHelper
        .removeData(key: secureStorageHelper.refreshTokenEndPoint);
    if (tokenRemovalResult.isLeft()) {
      cleanupFailure = tokenRemovalResult.swap().getOrElse(
        () => throw StateError('Expected an invalid-token cleanup failure'),
      );
    }

    final Either<Failure, Unit> sessionResult = await cacheHelper.saveData(
      key: cacheHelper.isLoggedIn,
      value: false,
    );
    if (sessionResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected a session-marker cleanup failure'),
      );
    }

    final Either<Failure, Unit> rememberMeResult = await cacheHelper.saveData(
      key: cacheHelper.wasRememberMe,
      value: false,
    );
    if (rememberMeResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = rememberMeResult.swap().getOrElse(
        () => throw StateError('Expected a Remember Me cleanup failure'),
      );
    }

    if (cleanupFailure != null) {
      showToast(
        text: 'Could not clear the saved login: ${cleanupFailure.message}',
        state: ToastStates.warning,
      );
    }

    return sessionResult.isRight();
  }
}
