import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';

import '../check_phone_cubit.dart';

class CheckPhoneHandler {
  final CheckPhoneCubit _cubit;
  final SendPhoneVerificationUseCase sendWhatsappVerificationUseCase;

  Timer? timer;
  CancelToken? cancelToken;
  bool _isSending = false;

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
    final normalizedPhone = phone.trim();
    if (_cubit.isClosed ||
        _isSending ||
        normalizedPhone.isEmpty ||
        _cubit.state.seconds > 0) {
      return;
    }

    _isSending = true;
    _cubit.emitCheckPhoneState(
      _cubit.state.copyWith(
        startLoading: true,
        activeContinueButton: false,
        clearError: true,
      ),
    );

    final sentCount = AppConstants.verifiedPhoneTimes[normalizedPhone] ?? 0;
    if (sentCount >= 5) {
      _fail('You have sent 5 verification codes to this phone');
      _isSending = false;
      return;
    }

    final requestToken = CancelToken();
    cancelToken = requestToken;

    try {
      final Either<Failure, String> result =
          await sendWhatsappVerificationUseCase.call(
            fullPhoneNumberWithPlusAndCountryKey: normalizedPhone,
            cancelToken: requestToken,
          );

      if (_cubit.isClosed || requestToken.isCancelled) return;

      result.fold((failure) => _fail(failure.message), (code) {
        _cubit.verificationCodeChallenge.issue(code);
        _cubit.myCode = null;
        _cubit.clearText = true;
        AppConstants.verifiedPhoneTimes[normalizedPhone] = sentCount + 1;
        showToast(
          text: /*kDebugMode ? code : 'Verification code sent'*/ code,
          state: ToastStates.success,
        );
        _cubit.emitCheckPhoneState(
          _cubit.state.copyWith(
            startLoading: false,
            seconds: 30,
            activeContinueButton: false,
            clearError: true,
          ),
        );
        startTimer();
      });
    } catch (error, stackTrace) {
      if (!_cubit.isClosed && !requestToken.isCancelled) {
        _fail(FailureMapper.fromObject(error, stackTrace).message);
      }
    } finally {
      _isSending = false;
    }
  }

  void _fail(String message) {
    if (_cubit.isClosed) return;
    showToast(text: message, state: ToastStates.error);
    _cubit.emitCheckPhoneState(
      _cubit.state.copyWith(
        startLoading: false,
        seconds: 0,
        errorMessage: message,
      ),
    );
  }

  void submitCode(String code) {
    if (_cubit.isClosed || _cubit.state.startLoading) return;

    _cubit.emitCheckPhoneState(
      _cubit.state.copyWith(startLoading: true, clearError: true),
    );
    if (_cubit.verificationCodeChallenge.verify(code)) {
      _cubit.emitSuccessState();
    } else {
      const message = 'Invalid or expired code';
      showToast(text: message, state: ToastStates.error);
      _cubit.myCode = null;
      _cubit.clearText = true;
      _cubit.emitCheckPhoneState(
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
    _cubit.emitCheckPhoneState(
      _cubit.state.copyWith(
        activeContinueButton: activeContinueButton,
        clearError: true,
      ),
    );
  }

  void dispose() {
    timer?.cancel();
    cancelToken?.cancel('Verification screen closed');
  }
}
