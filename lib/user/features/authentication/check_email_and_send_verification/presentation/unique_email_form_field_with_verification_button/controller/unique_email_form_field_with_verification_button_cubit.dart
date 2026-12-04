import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/text_form_fields/unique_email_form_field/controller/unique_email_form_field_cubit.dart';
import 'unique_email_form_field_with_verification_button_states.dart';
import 'handlers/unique_email_form_field_with_verification_button_handler.dart';

class UniqueEmailFormFieldWithVerificationButtonCubit extends Cubit<UniqueEmailFormFieldWithVerificationButtonStates> {
  final UniqueEmailFormFieldCubit uniqueEmailFormFieldCubit;
  late final UniqueEmailFormFieldWithVerificationButtonHandler uniqueEmailFormFieldWithVerificationButtonHandler;

  UniqueEmailFormFieldWithVerificationButtonCubit({required this.uniqueEmailFormFieldCubit}) : super(UniqueEmailFormFieldWithVerificationButtonStates.initial()) {
    uniqueEmailFormFieldWithVerificationButtonHandler = UniqueEmailFormFieldWithVerificationButtonHandler(this);
  }

  Future<void> verifyEmail({required bool isEmailShouldBeExists}) => uniqueEmailFormFieldWithVerificationButtonHandler.verifyEmail(isEmailShouldBeExists: isEmailShouldBeExists);

  void controlButtonState() => uniqueEmailFormFieldWithVerificationButtonHandler.emailListener();

  void updateEmailVerificationState({required EmailVerificationStatus emailVerificationStatus, bool? disableEmailVerificationButton}) {
    emit(state.copyWith(emailVerificationStatus: emailVerificationStatus, disableEmailVerificationButton: disableEmailVerificationButton));
  }

  void notifyVerifyEmailState() {
    emit(VerifyEmailState(previousState: state));
  }

  @override
  Future<void> close() async {
    await uniqueEmailFormFieldWithVerificationButtonHandler.dispose();
    await super.close();
    await uniqueEmailFormFieldCubit.close();
  }
}
