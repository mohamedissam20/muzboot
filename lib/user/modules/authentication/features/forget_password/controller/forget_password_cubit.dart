import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';

import 'forget_password_states.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordStates> {
  final EmailFormFieldCubit emailCubit;
  final SendPasswordRecoveryEmailUseCase sendPasswordRecoveryEmailUseCase;

  CancelToken? recoveryRequestCancelToken;

  ForgetPasswordCubit({required this.emailCubit, required this.sendPasswordRecoveryEmailUseCase, String? initialEmail}) : super(ForgetPasswordStates.initial()) {
    if (initialEmail != null) emailCubit.controller.text = initialEmail;
  }

  @override
  void emit(ForgetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    recoveryRequestCancelToken?.cancel();
    recoveryRequestCancelToken = null;
    await emailCubit.close();
    await super.close();
  }

  void stopLoading() {
    if (isClosed || !state.startLoading) return;

    emit(state.copyWith(startLoading: false));
  }

  Future<void> sendRecoveryCode() async {
    if (isClosed || state is NavigateToRecoveryOtpScreen || state.startLoading) {
      return;
    }

    final FormState? emailFormState = emailCubit.formKey.currentState;
    if (emailFormState == null || !emailFormState.validate()) {
      emailCubit.onSubmitInvalidForm();
      return;
    }

    final String email = emailCubit.controller.text.trim();

    emit(state.copyWith(startLoading: true));
    recoveryRequestCancelToken?.cancel();
    recoveryRequestCancelToken = CancelToken();

    final Either<Failure, Unit> recoveryEmailResult;
    try {
      recoveryEmailResult = await sendPasswordRecoveryEmailUseCase.call(email: email, cancelToken: recoveryRequestCancelToken!);
    } finally {
      recoveryRequestCancelToken?.cancel();
      recoveryRequestCancelToken = null;
    }

    if (isClosed) return;

    if (recoveryEmailResult.isLeft()) {
      final Failure failure = recoveryEmailResult.swap().getOrElse(() => throw StateError('Expected a password-recovery email failure'));
      emit(state.copyWith(startLoading: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    recoveryEmailResult.getOrElse(() => throw StateError('Expected a successful password-recovery email'));
    emit(NavigateToRecoveryOtpScreen(email: email));
  }
}
