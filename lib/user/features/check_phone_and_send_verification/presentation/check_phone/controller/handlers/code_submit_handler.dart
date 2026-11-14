import 'package:shopping/user/core/components/toast.dart';

import '../check_phone_cubit.dart';
import '../check_phone_states.dart';

class CodeSubmitHandler {
  final CheckPhoneCubit cubit;

  CodeSubmitHandler(this.cubit);

  void submitCode(String code) {
    if (cubit.isClosed || cubit.state.startLoading) return;

    cubit.emit(cubit.state.copyWith(startLoading: true, clearError: true));
    if (cubit.verificationCodeChallenge.verify(code)) {
      cubit.emit(SuccessfulState(previousState: cubit.state));
    } else {
      const String message = 'Invalid or expired code';
      showToast(text: message, state: ToastStates.error);
      cubit.myCode = null;
      cubit.clearText = true;
      cubit.emit(
        cubit.state.copyWith(
          startLoading: false,
          activeContinueButton: false,
          errorMessage: message,
        ),
      );
    }
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    if (cubit.isClosed) return;
    cubit.emit(
      cubit.state.copyWith(
        activeContinueButton: activeContinueButton,
        clearError: true,
      ),
    );
  }
}
