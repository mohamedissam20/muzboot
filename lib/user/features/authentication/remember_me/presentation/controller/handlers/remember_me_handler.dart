import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/domain.dart';
import 'package:shopping/user/features/authentication/remember_me/presentation/controller/remember_me_states.dart';

import '../remember_me_cubit.dart';

class RememberMeHandler {
  final RememberMeCubit cubit;
  final LoadRememberedAccountUseCase loadRememberedAccountUseCase;
  final ActivateSavedAccountUseCase activateSavedAccountUseCase;
  final PrepareForAnotherAccountUseCase prepareForAnotherAccountUseCase;
  final RemoveSavedAccountUseCase removeSavedAccountUseCase;
  final ClearInvalidSessionUseCase clearInvalidSessionUseCase;

  CancelToken? refreshTokenCancelToken;
  int loadRequestId = 0;

  RememberMeHandler(
    this.cubit, {
    required this.loadRememberedAccountUseCase,
    required this.activateSavedAccountUseCase,
    required this.prepareForAnotherAccountUseCase,
    required this.removeSavedAccountUseCase,
    required this.clearInvalidSessionUseCase,
  });

  Future<void> getUserData({required UserDataEntity? userData}) async {
    if (cubit.isClosed ||
        cubit.state.startLoading ||
        cubit.state.isSessionActionRunning) {
      return;
    }

    if (userData != null) {
      loadRequestId++;
      refreshTokenCancelToken?.cancel();
      refreshTokenCancelToken = null;
      updateUserData(userData);
      return;
    }
    loadRequestId++;
    final int currentLoadRequestId = loadRequestId;
    cubit.emit(cubit.state.copyWith(startLoading: true));
    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final Either<Failure, UserDataEntity> userDataResult;
    try {
      userDataResult = await loadRememberedAccountUseCase.call(
        cancelToken: refreshTokenCancelToken!,
      );
    } finally {
      if (currentLoadRequestId == loadRequestId) {
        refreshTokenCancelToken?.cancel();
        refreshTokenCancelToken = null;
      }
    }
    if (cubit.isClosed || currentLoadRequestId != loadRequestId) return;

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
        if (cubit.isClosed || currentLoadRequestId != loadRequestId) return;
      }
      emitFailure(failure, shouldGoToLogin: shouldGoToLogin);
      return;
    }

    updateUserData(
      userDataResult.getOrElse(
        () => throw StateError('Expected remembered-account data'),
      ),
    );
  }

  void updateUserData(UserDataEntity userData) {
    cubit.emit(
      cubit.state.copyWith(startLoading: false, userDataEntity: userData),
    );
  }

  Future<Either<Failure, Unit>> activateSavedAccount() async {
    if (cubit.state.userDataEntity == null) {
      return Left(
        CancelledRequestFailure(
          message: 'The saved account has not finished loading',
          rawError: StateError('Saved-account data is not available'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (!beginSessionAction()) {
      return Left(sessionActionInProgressFailure());
    }
    try {
      return await activateSavedAccountUseCase.call();
    } finally {
      finishSessionAction();
    }
  }

  Future<Either<Failure, Unit>> prepareForAnotherAccount() async {
    if (!beginSessionAction()) {
      return Left(sessionActionInProgressFailure());
    }
    try {
      return await prepareForAnotherAccountUseCase.call();
    } finally {
      finishSessionAction();
    }
  }

  Future<RemoveSavedAccountResultEntity> removeSavedAccount() async {
    if (!beginSessionAction()) {
      return RemoveSavedAccountResultEntity(
        savedAccountRemoved: false,
        savedAccountRemovalFailure: sessionActionInProgressFailure(),
      );
    }
    try {
      return await removeSavedAccountUseCase.call();
    } finally {
      finishSessionAction();
    }
  }

  bool beginSessionAction() {
    if (cubit.isClosed ||
        cubit.state.startLoading ||
        cubit.state.isSessionActionRunning) {
      return false;
    }
    cubit.emit(cubit.state.copyWith(isSessionActionRunning: true));
    return true;
  }

  void finishSessionAction() {
    if (cubit.isClosed) return;
    cubit.emit(cubit.state.copyWith(isSessionActionRunning: false));
  }

  CancelledRequestFailure sessionActionInProgressFailure() {
    return CancelledRequestFailure(
      message: 'Another account workflow is already in progress',
      rawError: StateError('An account workflow is already in progress'),
      stackTrace: StackTrace.current,
    );
  }

  void emitFailure(Failure failure, {required bool shouldGoToLogin}) {
    if (cubit.isClosed) return;
    cubit.emit(
      RememberMeFailureState(
        failure: failure,
        shouldGoToLogin: shouldGoToLogin,
        userDataEntity: cubit.state.userDataEntity,
      ),
    );
  }

  void dispose() {
    loadRequestId++;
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
