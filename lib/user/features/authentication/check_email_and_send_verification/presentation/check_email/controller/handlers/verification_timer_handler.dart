import 'dart:async';
import '../check_email_cubit.dart';

class VerificationTimerHandler {
  final CheckMailCubit _cubit;
  Timer? timer;

  VerificationTimerHandler(this._cubit);

  void startTimer() {
    if (_cubit.isClosed) return;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_cubit.isClosed) {
        timer.cancel();
        return;
      }

      if (_cubit.state.seconds > 0) {
        _cubit.emit(_cubit.state.copyWith(seconds: _cubit.state.seconds - 1));
      } else {
        timer.cancel();
      }
    });
  }

  void dispose() {
    timer?.cancel();
  }
}
