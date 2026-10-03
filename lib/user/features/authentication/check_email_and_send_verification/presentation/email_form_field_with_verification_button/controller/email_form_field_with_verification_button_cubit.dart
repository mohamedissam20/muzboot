import 'dart:async';

import 'package:email_validator/email_validator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/utils/app_constants.dart';
import '../../../../../../core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import '../../../../../../core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_states.dart';
import 'email_form_field_with_verification_button_states.dart';

class EmailFormFieldWithVerificationButtonCubit
    extends Cubit<EmailFormFieldWithVerificationButtonStates> {
  final ConditionalEmailFormFieldCubit emailFormFieldCubit;
  StreamSubscription<ConditionalEmailFormFieldStates>? _emailStateSubscription;

  EmailFormFieldWithVerificationButtonCubit({required this.emailFormFieldCubit})
    : super(EmailFormFieldWithVerificationButtonStates.initial()) {
    _emailStateSubscription = emailFormFieldCubit.stream.listen(emailStateListener);
    emailFormFieldCubit.controller.addListener(emailControllerListener);
  }

  @override
  Future<void> close() async {
    _emailStateSubscription?.cancel();
    emailFormFieldCubit.controller.removeListener(emailControllerListener);
    await emailFormFieldCubit.close();
    await super.close();
  }

  void emailStateListener(ConditionalEmailFormFieldStates emailState) {
    if (isClosed) return;
    emailListener();
  }

  void emailControllerListener() {
    if (isClosed) return;
    emailFormFieldCubit.isValidEmailFormat = EmailValidator.validate(
      emailFormFieldCubit.controller.text.trim(),
    );
    emailListener();
  }

  void emailListener() {
    if (isClosed) return;

    if (!AppConstants.verifiedEmails.contains(
      emailFormFieldCubit.controller.text.trim(),
    )) {
      emit(
        state.copyWith(
          emailVerificationStatus: EmailVerificationStatus.notVerified,
          disableEmailVerificationButton:
              !emailFormFieldCubit.isValidEmailFormat ||
              !emailFormFieldCubit.state.isValidField,
        ),
      );
    } else {
      emit(
        state.copyWith(
          disableEmailVerificationButton: true,
          emailVerificationStatus: EmailVerificationStatus.verified,
        ),
      );
    }
  }

  Future<void> verifyEmail({required bool isEmailShouldBeExists}) async {
    if (isClosed) return;

    final bool isVerified = await emailFormFieldCubit.isEmailExists(
      startVerifying: () {
        if (isClosed) return;
        emit(
          state.copyWith(
            emailVerificationStatus: EmailVerificationStatus.verifying,
          ),
        );
      },
      isEmailShouldBeExists: isEmailShouldBeExists,
    );

    if (isClosed) return;

    if (isVerified) {
      if (isEmailShouldBeExists) {
        emit(VerifyEmailState(previousState: state));
      } else {
        emit(
          state.copyWith(
            emailVerificationStatus: EmailVerificationStatus.notVerified,
          ),
        );
      }
    } else {
      if (isEmailShouldBeExists) {
        emit(
          state.copyWith(
            emailVerificationStatus: EmailVerificationStatus.notVerified,
          ),
        );
      } else {
        emit(VerifyEmailState(previousState: state));
      }
    }
  }

  void controlButtonState({required bool isDelayed}) async {
    if (isClosed) return;

    if (AppConstants.verifiedEmails.contains(
      emailFormFieldCubit.controller.text.trim(),
    )) {
      emit(
        state.copyWith(
          disableEmailVerificationButton: true,
          emailVerificationStatus: EmailVerificationStatus.verified,
        ),
      );
    } else {
      if (isDelayed) {
        await Future.delayed(const Duration(milliseconds: 300));
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          disableEmailVerificationButton:
              !emailFormFieldCubit.isValidEmailFormat ||
              !emailFormFieldCubit.state.isValidField,
          emailVerificationStatus: EmailVerificationStatus.notVerified,
        ),
      );
    }
  }
}
