import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/domain.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_states.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/invalid_session_cleanup_result_entity.dart';

import '../remind_me_cubit.dart';

class RemindMeHandler {
  final RemindMeCubit cubit;
  final LoadRememberedAccountUseCase loadRememberedAccountUseCase;
  final ActivateSavedAccountUseCase activateSavedAccountUseCase;
  final PrepareForAnotherAccountUseCase prepareForAnotherAccountUseCase;
  final RemoveSavedAccountUseCase removeSavedAccountUseCase;
  final ClearInvalidSessionUseCase clearInvalidSessionUseCase;

  CancelToken? refreshTokenCancelToken;

  RemindMeHandler(
    this.cubit, {
    required this.loadRememberedAccountUseCase,
    required this.activateSavedAccountUseCase,
    required this.prepareForAnotherAccountUseCase,
    required this.removeSavedAccountUseCase,
    required this.clearInvalidSessionUseCase,
  });

  Future<void> getUserData({required UserDataEntity? userData}) async {
    if (cubit.isClosed) return;

    if (userData != null) {
      updateUserData(userData);
      return;
    }
    if (cubit.state.startLoading) return;

    cubit.emit(cubit.state.copyWith(startLoading: true));
    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final Either<Failure, UserDataEntity> userDataResult;
    try {
      userDataResult = await loadRememberedAccountUseCase.call(
        cancelToken: refreshTokenCancelToken!,
      );
    } finally {
      refreshTokenCancelToken?.cancel();
      refreshTokenCancelToken = null;
    }
    if (cubit.isClosed) return;

    if (userDataResult.isLeft()) {
      final Failure failure = userDataResult.swap().getOrElse(
        () => throw StateError('Expected remembered-account failure'),
      );
      bool shouldGoToLogin =
          failure is CacheKeyNotFoundFailure ||
          failure is AuthFailure ||
          failure is NotFoundFailure;
      if (shouldGoToLogin) {
        shouldGoToLogin = await clearInvalidSession();
      }
      emitFailure(failure, shouldGoToLogin: shouldGoToLogin);
      return;
    }

    updateUserData(
      userDataResult.getOrElse(
        () => throw StateError('Expected remembered-account data'),
      ),
    );
    cubit.emit(cubit.state.copyWith(startLoading: false));
  }

  void updateUserData(UserDataEntity userData) {
    cubit.name =
        '${userData.userEntity.firstname} ${userData.userEntity.lastname}';
    cubit.image = userData.userEntity.image;
    cubit.navigationUserDataEntity = userData;
  }

  Future<Either<Failure, Unit>> activateSavedAccount() {
    return activateSavedAccountUseCase.call();
  }

  Future<Either<Failure, Unit>> prepareForAnotherAccount() {
    return prepareForAnotherAccountUseCase.call();
  }

  Future<RemoveSavedAccountResultEntity> removeSavedAccount() {
    return removeSavedAccountUseCase.call();
  }

  void emitFailure(Failure failure, {required bool shouldGoToLogin}) {
    if (cubit.isClosed) return;
    cubit.emit(
      FailureState(failure: failure, shouldGoToLogin: shouldGoToLogin),
    );
  }

  void dispose() {
    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = null;
  }

  Future<bool> clearInvalidSession() async {
    final InvalidSessionCleanupResultEntity result =
        await clearInvalidSessionUseCase.call();
    if (result.cleanupFailure != null) {
      showToast(
        text:
            'Could not clear the saved login: ${result.cleanupFailure!.message}',
        state: ToastStates.warning,
      );
    }
    return result.shouldGoToLogin;
  }
}
