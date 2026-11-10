import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../../domain/use_cases/send_email_verification_use_case.dart';
import '../check_email_cubit.dart';

class SendEmailHandler {
  final CheckMailCubit _cubit;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;

  CancelToken? cancelToken;
  bool _isSending = false;

  SendEmailHandler(this._cubit, {required this.sendEmailVerificationUseCase});

  Future<void> sendMessage({required String email}) async {
    final normalizedEmail = email.trim();
    final rateLimitKey = normalizedEmail.toLowerCase();
    if (_cubit.isClosed ||
        _isSending ||
        normalizedEmail.isEmpty ||
        _cubit.state.seconds > 0) {
      return;
    }

    _isSending = true;
    _cubit.emit(
      _cubit.state.copyWith(
        startLoading: true,
        activeContinueButton: false,
        clearError: true,
      ),
    );

    final sentCount = AppConstants.verifiedEmailTimes[rateLimitKey] ?? 0;
    if (sentCount >= 5) {
      _fail('You have sent 5 verification codes to this email');
      _isSending = false;
      return;
    }

    final requestToken = CancelToken();
    cancelToken = requestToken;

    try {
      final Either<Failure, String> result = await sendEmailVerificationUseCase
          .call(email: normalizedEmail, cancelToken: requestToken);

      if (_cubit.isClosed || requestToken.isCancelled) return;

      result.fold((failure) => _fail(failure.message), (code) {
        _cubit.verificationCodeChallenge.issue(code);
        _cubit.myCode = null;
        _cubit.clearText = true;
        AppConstants.verifiedEmailTimes[rateLimitKey] = sentCount + 1;
        showToast(
          text: /*kDebugMode ? code : 'Verification code sent'*/ code,
          state: ToastStates.success,
        );
        _cubit.emit(
          _cubit.state.copyWith(
            startLoading: false,
            seconds: 30,
            activeContinueButton: false,
            clearError: true,
          ),
        );
        _cubit.verificationTimerHandler.startTimer();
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
    _cubit.emit(
      _cubit.state.copyWith(
        startLoading: false,
        seconds: 0,
        errorMessage: message,
      ),
    );
  }

  void dispose() {
    cancelToken?.cancel('Verification screen closed');
  }
}
