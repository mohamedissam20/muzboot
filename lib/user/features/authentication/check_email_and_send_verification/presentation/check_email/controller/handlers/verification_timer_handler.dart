import 'dart:async';
import '../check_email_cubit.dart';

class VerificationTimerHandler {
  final CheckMailCubit cubit;
  Timer? timer;

  VerificationTimerHandler(this.cubit);

  void startTimer() {
    if (cubit.isClosed) return;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (cubit.isClosed) {
        timer.cancel();
        return;
      }

      if (cubit.state.seconds > 0) {
        cubit.emit(cubit.state.copyWith(seconds: cubit.state.seconds - 1));
      } else {
        timer.cancel();
      }
    });
  }

  void dispose() {
    timer?.cancel();
  }
}
