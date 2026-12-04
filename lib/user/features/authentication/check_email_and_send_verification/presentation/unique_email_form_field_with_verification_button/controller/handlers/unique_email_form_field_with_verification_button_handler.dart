import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../../../../core/utils/app_constants.dart';
import '../../../../../../../core/text_form_fields/unique_email_form_field/controller/unique_email_form_field_cubit.dart';
import '../../../../../../../core/text_form_fields/unique_email_form_field/controller/unique_email_form_field_states.dart';
import '../unique_email_form_field_with_verification_button_cubit.dart';
import '../unique_email_form_field_with_verification_button_states.dart';

class UniqueEmailFormFieldWithVerificationButtonHandler {
  final UniqueEmailFormFieldWithVerificationButtonCubit cubit;
  StreamSubscription<UniqueEmailFormFieldStates>? emailStateSubscription;

  UniqueEmailFormFieldWithVerificationButtonHandler(this.cubit) {
    cubit.uniqueEmailFormFieldCubit.controller.addListener(emailControllerListener);
  }

  void emailControllerListener() {
    if (cubit.isClosed) return;
    if (cubit.uniqueEmailFormFieldCubit.isFirstTime) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        emailListener();
      });
    } else {
      emailStateSubscription ??= cubit.uniqueEmailFormFieldCubit.stream.listen(emailStateListener);
      cubit.uniqueEmailFormFieldCubit.controller.removeListener(emailControllerListener);
    }
  }

  void emailStateListener(UniqueEmailFormFieldStates emailState) {
    if (cubit.isClosed) return;
    emailListener();
  }

  void emailListener() {
    if (cubit.isClosed) return;
    if (AppConstants.verifiedEmails.contains(cubit.uniqueEmailFormFieldCubit.controller.text.trim())) {
      cubit.updateEmailVerificationState(disableEmailVerificationButton: true, emailVerificationStatus: EmailVerificationStatus.verified);
    } else {
      cubit.updateEmailVerificationState(emailVerificationStatus: EmailVerificationStatus.notVerified, disableEmailVerificationButton: !cubit.uniqueEmailFormFieldCubit.isValidEmailFormat || !cubit.uniqueEmailFormFieldCubit.state.isValidField);
    }
  }

  Future<void> verifyEmail({required bool isEmailShouldBeExists}) async {
    if (cubit.isClosed || cubit.state.emailVerificationStatus == EmailVerificationStatus.verifying) {
      return;
    }

    final EmailExistenceCheckResult checkResult = await cubit.uniqueEmailFormFieldCubit.isEmailExists(
      startVerifying: () {
        if (cubit.isClosed) return;
        cubit.updateEmailVerificationState(emailVerificationStatus: EmailVerificationStatus.verifying);
      },
      isEmailShouldBeExists: isEmailShouldBeExists,
    );

    if (cubit.isClosed) return;

    if (UniqueEmailFormFieldWithVerificationButtonHandler.isSuccessState(checkResult: checkResult, isEmailShouldBeExists: isEmailShouldBeExists)) {
      cubit.notifyVerifyEmailState();
    } else {
      cubit.updateEmailVerificationState(emailVerificationStatus: EmailVerificationStatus.notVerified);
    }
  }

  static bool isSuccessState({required EmailExistenceCheckResult checkResult, required bool isEmailShouldBeExists}) {
    return switch (checkResult) {
      EmailExistenceCheckResult.exists => isEmailShouldBeExists,
      EmailExistenceCheckResult.doesNotExist => !isEmailShouldBeExists,
      EmailExistenceCheckResult.invalid || EmailExistenceCheckResult.failed => false,
    };
  }

  Future<void> dispose() async {
    await emailStateSubscription?.cancel();
    emailStateSubscription = null;
    cubit.uniqueEmailFormFieldCubit.controller.removeListener(emailControllerListener);
  }
}
