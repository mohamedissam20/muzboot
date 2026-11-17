import '../forget_password_cubit.dart';
import '../relied_cubits.dart';

class ForgetPasswordHandler {
  final ForgetPasswordCubit cubit;

  ForgetPasswordHandler(this.cubit);

  void handleEmailState(UniqueEmailFormFieldWithVerificationButtonStates emailState) {
    if (cubit.isClosed) return;

    if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verifying) {
      cubit.emit(cubit.state.copyWith(startLoading: true));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.notVerified) {
      cubit.emit(cubit.state.copyWith(startLoading: false));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verified) {
      cubit.emit(cubit.state.copyWith(startLoading: false));
    }
  }
}
