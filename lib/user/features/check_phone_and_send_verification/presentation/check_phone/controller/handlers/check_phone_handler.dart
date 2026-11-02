import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';

import '../check_phone_cubit.dart';

class CheckPhoneHandler {
  final CheckPhoneCubit _cubit;
  final SendPhoneVerificationUseCase sendWhatsappVerificationUseCase;

  Timer? timer;
  CancelToken? cancelToken;

  CheckPhoneHandler(
    this._cubit, {
    required this.sendWhatsappVerificationUseCase,
  });

  void startTimer() {
    if (_cubit.isClosed) return;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_cubit.isClosed) {
        timer.cancel();
        return;
      }
      if (_cubit.state.seconds > 0) {
        _cubit.emitCheckPhoneState(
          _cubit.state.copyWith(seconds: _cubit.state.seconds - 1),
        );
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> sendMessage({required String phone}) async {
    if (_cubit.isClosed) return;

    _cubit.emitCheckPhoneState(_cubit.state.copyWith(startLoading: true));
    await Future.delayed(const Duration(milliseconds: 100));
    if (_cubit.isClosed) return;

    if (AppConstants.verifiedPhoneTimes[phone] != null &&
        AppConstants.verifiedPhoneTimes[phone]! >= 5) {
      showToast(
        text: 'You have sent 5 verification codes to this phone',
        state: ToastStates.error,
      );
      _cubit.emitFailToSendPhone();
      return;
    }

    cancelToken?.cancel();
    cancelToken = CancelToken();

    final Either<Failure, String> result = await sendWhatsappVerificationUseCase.call(
      fullPhoneNumberWithPlusAndCountryKey: phone,
      cancelToken: cancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        _cubit.emitFailToSendPhone();
      },
      (String smsC) {
        showToast(text: smsC, state: ToastStates.success);
        _cubit.verificationCodeChallenge.issue(smsC);
        AppConstants.verifiedPhoneTimes[phone] =
            (AppConstants.verifiedPhoneTimes[phone] ?? 0) + 1;
        _cubit.emitCheckPhoneState(
          _cubit.state.copyWith(startLoading: false, seconds: 30),
        );
        startTimer();
      },
    );
  }

  void submitCode(String code) {
    if (_cubit.isClosed) return;

    _cubit.emitCheckPhoneState(_cubit.state.copyWith(startLoading: true));
    if (_cubit.verificationCodeChallenge.verify(code)) {
      _cubit.emitSuccessState();
    } else {
      showToast(text: 'Invalid or expired code', state: ToastStates.error);
      _cubit.myCode = null;
      _cubit.clearText = true;
      _cubit.emitCheckPhoneState(
        _cubit.state.copyWith(startLoading: false, activeContinueButton: false),
      );
    }
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    if (_cubit.isClosed) return;
    _cubit.emitCheckPhoneState(
      _cubit.state.copyWith(activeContinueButton: activeContinueButton),
    );
  }

  void dispose() {
    timer?.cancel();
    cancelToken?.cancel();
  }
}
