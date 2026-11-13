import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';

import '../../../../components/toast.dart';
import '../../../../failures/failure.dart';
import '../../../../failures/failure_mapper.dart';
import '../conditional_email_form_field_cubit.dart';

class ConditionalEmailFormFieldHandler {
  final ConditionalEmailFormFieldCubit cubit;

  ConditionalEmailFormFieldHandler(this.cubit);

  void onFieldChange() {
    if (cubit.isClosed) return;
    if (cubit.checkEmailExistenceCancelToken?.isCancelled == false) {
      cubit.checkEmailExistenceCancelToken!.cancel('Email address changed');
    }
    cubit.isValidEmailFormat = EmailValidator.validate(
      cubit.controller.text.trim(),
    );
    if (!cubit.isFirstTime) {
      if (cubit.formKey.currentState != null) {
        if (cubit.formKey.currentState!.validate()) {
          cubit.emit(cubit.state.copyWith(isValidField: true));
        } else {
          cubit.emit(cubit.state.copyWith(isValidField: false));
        }
      }
    }
  }

  void onSubmitInvalidForm() {
    if (cubit.isClosed) return;
    if (cubit.isFirstTime) cubit.isFirstTime = false;

    cubit.shake = true;
    cubit.emit(cubit.state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cubit.isClosed) return;
      cubit.shake = false;
    });
  }

  Future<EmailExistenceCheckResult> isEmailExists({
    required VoidCallback startVerifying,
    required bool isEmailShouldBeExists,
  }) async {
    if (cubit.isClosed || cubit.checkEmailExistenceCancelToken != null) {
      return EmailExistenceCheckResult.failed;
    }

    final FormState? formState = cubit.formKey.currentState;
    if (formState == null) {
      showToast(text: 'Email field is unavailable', state: ToastStates.error);
      return EmailExistenceCheckResult.invalid;
    }

    if (!formState.validate()) {
      cubit.onSubmitInvalidForm();
      return EmailExistenceCheckResult.invalid;
    }

    final String requestedEmail = cubit.controller.text.trim();
    cubit.checkEmailExistenceCancelToken = CancelToken();

    try {
      startVerifying();
      final Either<Failure, bool> checkResult = await cubit
          .checkEmailExistenceUseCase
          .call(
            email: requestedEmail,
            cancelToken: cubit.checkEmailExistenceCancelToken!,
          );

      if (cubit.isClosed ||
          cubit.checkEmailExistenceCancelToken!.isCancelled ||
          cubit.controller.text.trim() != requestedEmail) {
        return EmailExistenceCheckResult.failed;
      }

      if (checkResult.isLeft()) {
        final Failure failure = checkResult.swap().getOrElse(
          () => throw Exception(),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return EmailExistenceCheckResult.failed;
      }

      final bool isExisted = checkResult.getOrElse(() => throw Exception());
      final FormState? currentFormState = cubit.formKey.currentState;
      if (currentFormState == null) {
        return EmailExistenceCheckResult.failed;
      }

      if (isExisted) {
        if (!isEmailShouldBeExists) {
          cubit.isExistsEmail = true;
          if (!currentFormState.validate()) cubit.onSubmitInvalidForm();
        }
        return EmailExistenceCheckResult.exists;
      }

      if (isEmailShouldBeExists) {
        cubit.isExistsEmail = false;
        if (!currentFormState.validate()) cubit.onSubmitInvalidForm();
      }
      return EmailExistenceCheckResult.doesNotExist;
    } catch (error, stackTrace) {
      if (!cubit.isClosed &&
          cubit.checkEmailExistenceCancelToken?.isCancelled != true) {
        showToast(
          text: FailureMapper.fromObject(error, stackTrace).message,
          state: ToastStates.error,
        );
      }
      return EmailExistenceCheckResult.failed;
    } finally {
      cubit.checkEmailExistenceCancelToken?.cancel(
        'Email existence check completed',
      );
      cubit.checkEmailExistenceCancelToken = null;
    }
  }
}
