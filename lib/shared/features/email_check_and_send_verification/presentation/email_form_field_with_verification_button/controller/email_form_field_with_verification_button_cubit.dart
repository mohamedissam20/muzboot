import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/conditional_email_form_field/controller/conditional_email_form_field_states.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';

import '../../../../../app_constants.dart';

class EmailFormFieldWithVerificationButtonCubit extends Cubit<EmailFormFieldWithVerificationButtonStates> {
  final ConditionalEmailFormFieldCubit emailFormFieldCubit;

  EmailFormFieldWithVerificationButtonCubit({required this.emailFormFieldCubit}) : super(EmailFormFieldWithVerificationButtonStates.initial()) {
    emailFormFieldCubit.stream.listen(emailStateListener);
    emailFormFieldCubit.controller.addListener(emailControllerListener);
  }

  @override
  Future<void> close() {
    emailFormFieldCubit.close();
    return super.close();
  }

  void emailStateListener(ConditionalEmailFormFieldStates emailState) {
    emailListener();
  }

  void emailControllerListener() {
    emailListener();
  }

  void emailListener() {
    if (!AppConstants.verifiedEmails.contains(emailFormFieldCubit.controller.text.trim())) {
      emit(state.copyWith(emailVerificationStatus: EmailVerificationStatus.notVerified, disableEmailVerificationButton: !emailFormFieldCubit.isValidEmailFormat || !emailFormFieldCubit.state.isValidField));
    } else {
      emit(state.copyWith(disableEmailVerificationButton: true, emailVerificationStatus: EmailVerificationStatus.verified));
    }
  }

  Future<void> verifyEmail({required bool isEmailShouldBeExists}) async {
    if (await emailFormFieldCubit.isEmailExists(
      startVerifying: () => emit(state.copyWith(emailVerificationStatus: EmailVerificationStatus.verifying)),
      isEmailShouldBeExists: isEmailShouldBeExists,
    )) {
      if (isEmailShouldBeExists) {
        emit(VerifyEmailState(previousState: state));
      } else {
        emit(state.copyWith(emailVerificationStatus: EmailVerificationStatus.notVerified));
      }
    } else {
      if (isEmailShouldBeExists) {
        emit(state.copyWith(emailVerificationStatus: EmailVerificationStatus.notVerified));
      } else {
        emit(VerifyEmailState(previousState: state));
      }
    }
  }

  void handleBackToThePage({required bool isDelayed}) async {
    if (AppConstants.verifiedEmails.contains(emailFormFieldCubit.controller.text.trim())) {
      if (isDelayed) {
        await Future.delayed(Routes.transitionDuration);
      }
      emit(state.copyWith(disableEmailVerificationButton: true, emailVerificationStatus: EmailVerificationStatus.verified));
    } else {
      if (isDelayed) {
        await Future.delayed(Routes.transitionDuration);
      }
      emit(state.copyWith(disableEmailVerificationButton: !emailFormFieldCubit.isValidEmailFormat || !emailFormFieldCubit.state.isValidField, emailVerificationStatus: EmailVerificationStatus.notVerified));
    }
  }
}
