import 'package:shopping/user/core/components/toast.dart';
import '../check_email_cubit.dart';
import '../check_email_states.dart';

class CodeSubmitHandler {
  final CheckMailCubit _cubit;

  CodeSubmitHandler(this._cubit);

  void submitCode(String code) {
    if (_cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: true));
    if (_cubit.verificationCodeChallenge.verify(code)) {
      _cubit.emit(SuccessfulState(previousState: _cubit.state));
    } else {
      showToast(text: "Invalid or expired code", state: ToastStates.error);
      _cubit.myCode = null;
      _cubit.clearText = true;
      _cubit.emit(
        _cubit.state.copyWith(
          startLoading: false,
          activeContinueButton: false,
        ),
      );
    }
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(activeContinueButton: activeContinueButton));
  }
}
