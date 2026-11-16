import 'dart:async';

import 'package:email_validator/email_validator.dart';

import '../../../../../../../core/utils/app_constants.dart';
import '../../../../../../../core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import '../../../../../../../core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_states.dart';
import '../email_form_field_with_verification_button_cubit.dart';
import '../email_form_field_with_verification_button_states.dart';

class EmailFormFieldWithVerificationButtonHandler {
  final EmailFormFieldWithVerificationButtonCubit cubit;
  StreamSubscription<ConditionalEmailFormFieldStates>? emailStateSubscription;

  EmailFormFieldWithVerificationButtonHandler(this.cubit);

  void subscribe() {
    emailStateSubscription = cubit.emailFormFieldCubit.stream.listen(emailStateListener);
    cubit.emailFormFieldCubit.controller.addListener(emailControllerListener);
  }

  void emailStateListener(ConditionalEmailFormFieldStates emailState) {
    if (cubit.isClosed) return;
    emailListener();
  }

  void emailControllerListener() {
    if (cubit.isClosed) return;
    cubit.emailFormFieldCubit.isValidEmailFormat = EmailValidator.validate(cubit.emailFormFieldCubit.controller.text.trim());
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

    handleEmailExistenceCheckResult(checkResult: checkResult, isEmailShouldBeExists: isEmailShouldBeExists);
  }

  void handleEmailExistenceCheckResult({required EmailExistenceCheckResult checkResult, required bool isEmailShouldBeExists}) {
    if (shouldNavigateToEmailVerification(checkResult: checkResult, isEmailShouldBeExists: isEmailShouldBeExists)) {
      cubit.notifyVerifyEmailState();
    } else {
      cubit.updateEmailVerificationState(emailVerificationStatus: EmailVerificationStatus.notVerified);
    }
  }

  void controlButtonState() async {
    if (cubit.isClosed) return;

    if (AppConstants.verifiedEmails.contains(cubit.emailFormFieldCubit.controller.text.trim())) {
      cubit.updateEmailVerificationState(disableEmailVerificationButton: true, emailVerificationStatus: EmailVerificationStatus.verified);
    } else {
      scheduleMicrotask(() => cubit.updateEmailVerificationState(disableEmailVerificationButton: !cubit.emailFormFieldCubit.isValidEmailFormat || !cubit.emailFormFieldCubit.state.isValidField, emailVerificationStatus: EmailVerificationStatus.notVerified));
    }
  }

  Future<void> dispose() async {
    await emailStateSubscription?.cancel();
    emailStateSubscription = null;
    cubit.emailFormFieldCubit.controller.removeListener(emailControllerListener);
  }
}
