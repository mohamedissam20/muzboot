import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../../../../domain/use_cases/send_email_verification_use_case.dart';
import '../check_email_cubit.dart';
import '../check_email_states.dart';

class SendEmailHandler {
  final CheckMailCubit _cubit;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;

  CancelToken? cancelToken;

  SendEmailHandler(
    this._cubit, {
    required this.sendEmailVerificationUseCase,
  });

  Future<void> sendMessage({required String email}) async {
    if (_cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

    // Wait slightly to ensure BlocListener is fully mounted and can listen to this state change
    await Future.delayed(const Duration(milliseconds: 100));

    if (_cubit.isClosed) return;

    if (AppConstants.verifiedEmailTimes[email] != null &&
        AppConstants.verifiedEmailTimes[email]! >= 5) {
      showToast(
        text: "You have sent 5 verification codes to this email",
        state: ToastStates.error,
      );
      if (!_cubit.isClosed) {
        _cubit.emit(FailToSendEmail(previousState: _cubit.state));
      }
      return;
    }

    cancelToken = CancelToken();

    final Either<Failure, String> result = await sendEmailVerificationUseCase
        .call(email: email, cancelToken: cancelToken!);

    if (_cubit.isClosed) return;

    result.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        _cubit.emit(FailToSendEmail(previousState: _cubit.state));
      },
      (String smsC) {
        showToast(text: smsC, state: ToastStates.success);
        _cubit.verificationCodeChallenge.issue(smsC);
        AppConstants.verifiedEmailTimes[email] =
            (AppConstants.verifiedEmailTimes[email] ?? 0) + 1;
        _cubit.emit(_cubit.state.copyWith(startLoading: false, seconds: 30));
        _cubit.verificationTimerHandler.startTimer();
      },
    );
  }

  void dispose() {
    cancelToken?.cancel();
  }
}
