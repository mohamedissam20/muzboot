import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failure_mapper.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/refresh_remembered_session_use_case.dart';

import 'remember_me_states.dart';

class RememberMeCubit extends Cubit<RememberMeStates> {
  final RefreshRememberedSessionUseCase refreshRememberedSessionUseCase;
  final ActivateSavedAccountUseCase activateSavedAccountUseCase;
  final RemoveSavedAccountUseCase removeSavedAccountUseCase;

  CancelToken? refreshRememberedSessionCancelToken;

  RememberMeCubit({required this.refreshRememberedSessionUseCase, required this.activateSavedAccountUseCase, required this.removeSavedAccountUseCase, SessionEntity? initialSession}) : super(initialSession == null ? RememberMeStates.initial() : RememberMeStates(sessionEntity: initialSession));

  @override
  void emit(RememberMeStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    refreshRememberedSessionCancelToken?.cancel();
    refreshRememberedSessionCancelToken = null;
    return super.close();
  }

  Future<void> loadSavedAccount() async {
    if (isClosed || state.isAnyActionLoading || state.sessionEntity != null || state is NavigateToHomeAfterSavedAccountActivated || state is NavigateToSignInAfterSavedAccountRemoved) {
      return;
    }

    emit(RememberMeStates.initial().copyWith(isLoadingSavedAccount: true));
    refreshRememberedSessionCancelToken?.cancel();
    refreshRememberedSessionCancelToken = CancelToken();

    final Either<Failure, SessionEntity> result;
    try {
      result = await refreshRememberedSessionUseCase.call(cancelToken: refreshRememberedSessionCancelToken!);
    } finally {
      refreshRememberedSessionCancelToken?.cancel();
      refreshRememberedSessionCancelToken = null;
    }

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a remembered-session refresh failure'));
      final bool shouldGoToSignIn = AuthenticationFailureMapper.isSavedAccountUnavailableFailure(failure);
      emit(RememberMeFailureState(failure: failure, shouldGoToSignIn: shouldGoToSignIn));
      return;
    }

    final SessionEntity sessionEntity = result.getOrElse(() => throw StateError('Expected a refreshed remembered session'));
    emit(RememberMeStates(sessionEntity: sessionEntity));
  }

  Future<void> activateSavedAccount() async {
    final SessionEntity? sessionEntity = state.sessionEntity;
    if (isClosed || state.isAnyActionLoading || sessionEntity == null || state is NavigateToHomeAfterSavedAccountActivated || state is NavigateToSignInAfterSavedAccountRemoved) {
      return;
    }

    emit(state.copyWith(isActivatingSavedAccount: true));
    final Either<Failure, AuthenticationUserEntity> result = await activateSavedAccountUseCase.call(session: sessionEntity);

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a saved-account activation failure'));
      emit(state.copyWith(isActivatingSavedAccount: false));
      showToast(text: 'This saved account could not be opened: ${failure.message}', state: ToastStates.error);
      return;
    }

    final AuthenticationUserEntity authenticationUserEntity = result.getOrElse(() => throw StateError('Expected the activated authentication user'));
    emit(NavigateToHomeAfterSavedAccountActivated(authenticationUserEntity: authenticationUserEntity, sessionEntity: sessionEntity));
  }

  Future<void> removeSavedAccount() async {
    if (isClosed || state.isAnyActionLoading || state is NavigateToHomeAfterSavedAccountActivated || state is NavigateToSignInAfterSavedAccountRemoved) {
      return;
    }

    emit(state.copyWith(isRemovingSavedAccount: true));
    final Either<Failure, RemoveSavedAccountResultEntity> result = await removeSavedAccountUseCase.call();

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a saved-account removal failure'));
      emit(state.copyWith(isRemovingSavedAccount: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    final RemoveSavedAccountResultEntity removalResult = result.getOrElse(() => throw StateError('Expected a saved-account removal result'));
    if (!removalResult.savedAccountRemoved) {
      final Failure failure = removalResult.savedAccountRemovalFailure ?? removalResult.sessionCleanupFailure ?? const UnknownFailure(message: 'Could not remove the saved account.');
      emit(state.copyWith(isRemovingSavedAccount: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    emit(const NavigateToSignInAfterSavedAccountRemoved());
  }
}
