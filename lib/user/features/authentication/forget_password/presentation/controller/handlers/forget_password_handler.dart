import '../forget_password_cubit.dart';
import '../forget_password_states.dart';
import '../relied_cubits.dart';

class ForgetPasswordHandler {
  final ForgetPasswordCubit cubit;

  ForgetPasswordHandler(this.cubit);

  void handleEmailState(EmailFormFieldWithVerificationButtonStates emailState) {
    if (cubit.isClosed) return;

    if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verifying) {
      cubit.emit(cubit.state.copyWith(startLoading: true));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.notVerified) {
      cubit.emit(cubit.state.copyWith(startLoading: false));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verified) {
      final String email = cubit.emailCubit.emailFormFieldCubit.controller.text
          .trim();
      cubit.emit(SuccessfulState(email: email));
    }
  }
}
