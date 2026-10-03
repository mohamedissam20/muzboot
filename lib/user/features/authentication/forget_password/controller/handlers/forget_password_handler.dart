import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';

import '../forget_password_cubit.dart';
import '../forget_password_states.dart';

class ForgetPasswordHandler {
  final ForgetPasswordCubit _cubit;

  ForgetPasswordHandler(this._cubit);

  void handleEmailState(EmailFormFieldWithVerificationButtonStates emailState) {
    if (_cubit.isClosed) return;

    if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verifying) {
      _cubit.emit(_cubit.state.copyWith(startLoading: true));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.notVerified) {
      _cubit.emit(_cubit.state.copyWith(startLoading: false));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verified) {
      _cubit.emit(
        SuccessfulState(
          previousState: _cubit.state,
          email: _cubit.emailCubit.emailFormFieldCubit.controller.text.trim(),
        ),
      );
    }
  }
}
