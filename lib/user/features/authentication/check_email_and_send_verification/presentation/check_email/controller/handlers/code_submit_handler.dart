import 'package:shopping/user/core/components/toast.dart';
import '../check_email_cubit.dart';
import '../check_email_states.dart';

class CodeSubmitHandler {
  final CheckMailCubit _cubit;

  CodeSubmitHandler(this._cubit);

  void submitCode(String code) {
    if (_cubit.isClosed || _cubit.state.startLoading) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: true, clearError: true));
    if (_cubit.verificationCodeChallenge.verify(code)) {
      _cubit.emit(SuccessfulState(previousState: _cubit.state));
    } else {
      const message = "Invalid or expired code";
      showToast(text: message, state: ToastStates.error);
      _cubit.myCode = null;
      _cubit.clearText = true;
      _cubit.emit(
        _cubit.state.copyWith(
          startLoading: false,
          activeContinueButton: false,
          errorMessage: message,
        ),
      );
    }
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    if (_cubit.isClosed) return;
    _cubit.emit(
      _cubit.state.copyWith(
        activeContinueButton: activeContinueButton,
        clearError: true,
      ),
    );
  }
}
