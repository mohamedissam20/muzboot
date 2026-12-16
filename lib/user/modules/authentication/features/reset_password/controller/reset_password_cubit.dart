import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/reset_password_use_case.dart';

import 'reset_password_states.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordStates> {
  final String accessToken;
  final ResetPasswordUseCase resetPasswordUseCase;
  final PasswordFormFieldCubit newPasswordCubit;
  final PasswordFormFieldCubit confirmNewPasswordCubit;

  bool performAnimation = true;
  CancelToken? resetPasswordRequestCancelToken;

  ResetPasswordCubit({
    required this.accessToken,
    required this.resetPasswordUseCase,
    required this.newPasswordCubit,
    required this.confirmNewPasswordCubit,
  }) : super(ResetPasswordStates.initial());

  @override
  void emit(ResetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    resetPasswordRequestCancelToken?.cancel();
    resetPasswordRequestCancelToken = null;

    final Future<void> closeFuture = super.close();
    await newPasswordCubit.close();
    await confirmNewPasswordCubit.close();
    await closeFuture;
  }

  Future<void> resetPassword() async {
    if (isClosed ||
        state.startLoading ||
        state is NavigateToSignInAfterPasswordReset) {
      return;
    }

    if (!validateForm()) return;

    final String password = newPasswordCubit.controller.text;

    emit(state.copyWith(startLoading: true));
    resetPasswordRequestCancelToken?.cancel();
    resetPasswordRequestCancelToken = CancelToken();

    final Either<Failure, AuthenticationUserEntity> result;
    try {
      result = await resetPasswordUseCase.call(
        password: password,
        accessToken: accessToken,
        cancelToken: resetPasswordRequestCancelToken!,
      );
    } finally {
      resetPasswordRequestCancelToken?.cancel();
      resetPasswordRequestCancelToken = null;
    }

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a password-reset failure'),
      );
      emit(state.copyWith(startLoading: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    result.getOrElse(
      () => throw StateError('Expected a successful password reset'),
    );
    showToast(
      text: 'Your password has been reset. Sign in with your new password.',
      state: ToastStates.success,
    );
    emit(const NavigateToSignInAfterPasswordReset());
  }

  void onNewPasswordChanged() {
    confirmNewPasswordCubit.revalidatePasswordMatchAfterSubmit();
  }

  bool validateForm() {
    final FormState? newPasswordFormState =
        newPasswordCubit.formKey.currentState;
    final FormState? confirmNewPasswordFormState =
        confirmNewPasswordCubit.formKey.currentState;
    if (newPasswordFormState == null || confirmNewPasswordFormState == null) {
      return false;
    }

    bool areAllFieldsValid = true;
    if (!newPasswordFormState.validate()) {
      newPasswordCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (!confirmNewPasswordFormState.validate()) {
      confirmNewPasswordCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }

    return areAllFieldsValid && !isClosed;
  }
}
