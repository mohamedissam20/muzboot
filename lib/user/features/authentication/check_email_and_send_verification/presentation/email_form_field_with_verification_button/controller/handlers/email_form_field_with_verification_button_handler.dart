import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../../../core/utils/app_constants.dart';
import '../../../../../../../core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import '../../../../../../../core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_states.dart';
import '../email_form_field_with_verification_button_cubit.dart';
import '../email_form_field_with_verification_button_states.dart';

class EmailFormFieldWithVerificationButtonHandler {
  final EmailFormFieldWithVerificationButtonCubit cubit;
  StreamSubscription<ConditionalEmailFormFieldStates>? emailStateSubscription;

  EmailFormFieldWithVerificationButtonHandler(this.cubit) {
    cubit.emailFormFieldCubit.controller.addListener(emailControllerListener);
  }

  void emailControllerListener() {
    if (cubit.isClosed) return;
    if (cubit.emailFormFieldCubit.isFirstTime) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        emailListener();
      });
    } else {
      emailStateSubscription ??= cubit.emailFormFieldCubit.stream.listen(emailStateListener);
      cubit.emailFormFieldCubit.controller.removeListener(emailControllerListener);
    }
  }

  void emailStateListener(ConditionalEmailFormFieldStates emailState) {
    if (cubit.isClosed) return;
    emailListener();
  }

  void emailListener() {
    if (cubit.isClosed) return;
    if (AppConstants.verifiedEmails.contains(cubit.emailFormFieldCubit.controller.text.trim())) {
      cubit.updateEmailVerificationState(disableEmailVerificationButton: true, emailVerificationStatus: EmailVerificationStatus.verified);
    } else {
      cubit.updateEmailVerificationState(emailVerificationStatus: EmailVerificationStatus.notVerified, disableEmailVerificationButton: !cubit.emailFormFieldCubit.isValidEmailFormat || !cubit.emailFormFieldCubit.state.isValidField);
    }
  }

  Future<void> verifyEmail({required bool isEmailShouldBeExists}) async {
    if (cubit.isClosed || cubit.state.emailVerificationStatus == EmailVerificationStatus.verifying) {
      return;
    }

    final EmailExistenceCheckResult checkResult = await cubit.emailFormFieldCubit.isEmailExists(
      startVerifying: () {
        if (cubit.isClosed) return;
        cubit.updateEmailVerificationState(emailVerificationStatus: EmailVerificationStatus.verifying);
      },
      isEmailShouldBeExists: isEmailShouldBeExists,
    );

    if (cubit.isClosed) return;

    if (isSuccessState(checkResult: checkResult, isEmailShouldBeExists: isEmailShouldBeExists)) {
      cubit.notifyVerifyEmailState();
    } else {
      cubit.updateEmailVerificationState(emailVerificationStatus: EmailVerificationStatus.notVerified);
    }
  }

  bool isSuccessState({required EmailExistenceCheckResult checkResult, required bool isEmailShouldBeExists}) {
    return switch (checkResult) {
      EmailExistenceCheckResult.exists => isEmailShouldBeExists,
      EmailExistenceCheckResult.doesNotExist => !isEmailShouldBeExists,
      EmailExistenceCheckResult.invalid || EmailExistenceCheckResult.failed => false,
    };
  }

  Future<void> dispose() async {
    await emailStateSubscription?.cancel();
    emailStateSubscription = null;
    cubit.emailFormFieldCubit.controller.removeListener(emailControllerListener);
  }
}
