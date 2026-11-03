import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';

import '../../../../components/toast.dart';
import '../../../../failures/failure.dart';
import '../conditional_email_form_field_cubit.dart';

class ConditionalEmailFormFieldHandler {
  final ConditionalEmailFormFieldCubit _cubit;

  ConditionalEmailFormFieldHandler(this._cubit);

  void onFieldChange() {
    if (_cubit.isClosed) return;
    _cubit.isValidEmailFormat = EmailValidator.validate(
      _cubit.controller.text.trim(),
    );
    if (!_cubit.isFirstTime) {
      if (_cubit.formKey.currentState != null) {
        if (_cubit.formKey.currentState!.validate()) {
          _cubit.emit(_cubit.state.copyWith(isValidField: true));
        } else {
          _cubit.emit(_cubit.state.copyWith(isValidField: false));
        }
      }
    }
  }

  void onSubmitInvalidForm() {
    if (_cubit.isClosed) return;
    if (_cubit.isFirstTime) _cubit.isFirstTime = false;

    _cubit.shake = true;
    _cubit.emit(_cubit.state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.isClosed) return;
      _cubit.shake = false;
    });
  }

  Future<EmailExistenceCheckResult> isEmailExists({
    required VoidCallback startVerifying,
    required bool isEmailShouldBeExists,
  }) async {
    if (_cubit.isClosed) return EmailExistenceCheckResult.failed;
    if (_cubit.formKey.currentState != null) {
      if (_cubit.formKey.currentState!.validate()) {
        startVerifying();
        final CancelToken cancelToken = CancelToken();
        _cubit.checkEmailExistenceCancelToken = cancelToken;

        final Either<Failure, bool> checkResult = await _cubit
            .checkEmailExistenceUseCase
            .call(
              email: _cubit.controller.text.trim(),
              cancelToken: cancelToken,
            );

        if (_cubit.isClosed) return EmailExistenceCheckResult.failed;

        return checkResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            return EmailExistenceCheckResult.failed;
          },
          (bool isExisted) {
            if (isExisted) {
              if (!isEmailShouldBeExists) {
                _cubit.isExistsEmail = true;
                if (!_cubit.formKey.currentState!.validate()) {
                  _cubit.onSubmitInvalidForm();
                }
              }
              return EmailExistenceCheckResult.exists;
            }
            if (isEmailShouldBeExists) {
              _cubit.isExistsEmail = false;
              if (!_cubit.formKey.currentState!.validate()) {
                _cubit.onSubmitInvalidForm();
              }
            }
            return EmailExistenceCheckResult.doesNotExist;
          },
        );
      }
      _cubit.onSubmitInvalidForm();
      return EmailExistenceCheckResult.invalid;
    }
    showToast(text: 'something went error', state: ToastStates.error);
    return EmailExistenceCheckResult.invalid;
  }
}
