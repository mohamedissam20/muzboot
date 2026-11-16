import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'email_form_field_with_verification_button_states.dart';
import 'handlers/email_form_field_with_verification_button_handler.dart';

class EmailFormFieldWithVerificationButtonCubit extends Cubit<EmailFormFieldWithVerificationButtonStates> {
  final ConditionalEmailFormFieldCubit emailFormFieldCubit;
  late final EmailFormFieldWithVerificationButtonHandler emailFormFieldWithVerificationButtonHandler;

  EmailFormFieldWithVerificationButtonCubit({required this.emailFormFieldCubit}) : super(EmailFormFieldWithVerificationButtonStates.initial()) {
    emailFormFieldWithVerificationButtonHandler = EmailFormFieldWithVerificationButtonHandler(this);
    emailFormFieldWithVerificationButtonHandler.subscribe();
  }

  Future<void> verifyEmail({required bool isEmailShouldBeExists}) => emailFormFieldWithVerificationButtonHandler.verifyEmail(isEmailShouldBeExists: isEmailShouldBeExists);

  void controlButtonState() => emailFormFieldWithVerificationButtonHandler.controlButtonState();

  void updateEmailVerificationState({required EmailVerificationStatus emailVerificationStatus, bool? disableEmailVerificationButton}) {
    emit(state.copyWith(emailVerificationStatus: emailVerificationStatus, disableEmailVerificationButton: disableEmailVerificationButton));
  }

  void notifyVerifyEmailState() {
    emit(VerifyEmailState(previousState: state));
  }

  @override
  Future<void> close() async {
    await emailFormFieldWithVerificationButtonHandler.dispose();
    await super.close();
    await emailFormFieldCubit.close();
  }
}
