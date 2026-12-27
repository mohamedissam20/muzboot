import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failures.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/resend_email_verification_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_email_otp_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_password_recovery_otp_use_case.dart';

import 'verify_otp_states.dart';

class VerifyOtpCubit extends Cubit<VerifyOtpStates> {
  final String email;
  final VerifyOtpFlow flow;
  final VerifyEmailOtpUseCase verifyEmailOtpUseCase;
  final VerifyPasswordRecoveryOtpUseCase verifyPasswordRecoveryOtpUseCase;
  final ResendEmailVerificationUseCase resendEmailVerificationUseCase;
  final SendPasswordRecoveryEmailUseCase sendPasswordRecoveryEmailUseCase;

  String? enteredCode;
  CancelToken? requestCancelToken;
  Timer? resendTimer;

  VerifyOtpCubit({required String email, required this.flow, required this.verifyEmailOtpUseCase, required this.verifyPasswordRecoveryOtpUseCase, required this.resendEmailVerificationUseCase, required this.sendPasswordRecoveryEmailUseCase}) : email = email.trim(), super(VerifyOtpStates.initial()) {
    startResendTimer();
  }

  @override
  void emit(VerifyOtpStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    resendTimer?.cancel();
    resendTimer = null;
    requestCancelToken?.cancel();
    requestCancelToken = null;
    return super.close();
  }

  void stopLoading() {
    if (isClosed || !state.isAnyActionLoading) return;

    emit(state.copyWith(isVerifyingCode: false, isResendingCode: false));
  }

  void onCodeChanged(String code) {
    if (isClosed || state.isAnyActionLoading) return;

    final bool isCodeComplete = RegExp(r'^\d{6}$').hasMatch(code);
    enteredCode = isCodeComplete ? code : null;
    emit(state.copyWith(activeContinueButton: isCodeComplete, clearText: false, clearError: true));
  }

  void onCodeComplete(String code) {
    if (isClosed || state.isAnyActionLoading) return;

    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      enteredCode = null;
      emit(state.copyWith(activeContinueButton: false, clearError: true));
      return;
    }

    enteredCode = code;
    emit(state.copyWith(activeContinueButton: true, clearError: true));
  }

  Future<void> verifyCode() async {
    final String? code = enteredCode;
    if (isClosed || state.isAnyActionLoading || state is NavigateToHomeAfterEmailVerification || state is NavigateToResetPasswordAfterRecovery || !state.activeContinueButton || code == null || !RegExp(r'^\d{6}$').hasMatch(code) || email.isEmpty) {
      return;
    }

    emit(state.copyWith(isVerifyingCode: true, clearError: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    if (flow != VerifyOtpFlow.passwordRecovery) {
      final Either<Failure, AuthenticationUserEntity> result;
      try {
        result = await verifyEmailOtpUseCase.call(email: email, token: code, cancelToken: requestCancelToken!);
      } finally {
        requestCancelToken?.cancel();
        requestCancelToken = null;
      }

      if (isClosed) return;

      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(() => throw StateError('Expected an email-verification failure'));
        handleVerificationFailure(failure);
        return;
      }

      final AuthenticationUserEntity authenticationUserEntity = result.getOrElse(() => throw StateError('Expected a verified authentication user'));
      enteredCode = null;
      resendTimer?.cancel();
      resendTimer = null;
      emit(NavigateToHomeAfterEmailVerification(previousState: state, authenticationUserEntity: authenticationUserEntity));
      return;
    }

    final Either<Failure, SessionEntity> result;
    try {
      result = await verifyPasswordRecoveryOtpUseCase.call(email: email, token: code, cancelToken: requestCancelToken!);
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a password-recovery verification failure'));
      handleVerificationFailure(failure);
      return;
    }

    final SessionEntity sessionEntity = result.getOrElse(() => throw StateError('Expected a verified password-recovery session'));
    enteredCode = null;
    resendTimer?.cancel();
    resendTimer = null;
    emit(NavigateToResetPasswordAfterRecovery(previousState: state, email: email, accessToken: sessionEntity.accessToken));
  }

  Future<void> resendCode() async {
    if (isClosed || state.isAnyActionLoading || state is NavigateToHomeAfterEmailVerification || state is NavigateToResetPasswordAfterRecovery || state.seconds > 0 || email.isEmpty) {
      return;
    }

    emit(state.copyWith(isResendingCode: true, clearError: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final Either<Failure, Unit> result;
    try {
      if (flow != VerifyOtpFlow.passwordRecovery) {
        result = await resendEmailVerificationUseCase.call(email: email, cancelToken: requestCancelToken!);
      } else {
        result = await sendPasswordRecoveryEmailUseCase.call(email: email, cancelToken: requestCancelToken!);
      }
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected an OTP-resend failure'));
      emit(state.copyWith(isResendingCode: false, errorMessage: failure.message));
      return;
    }

    result.getOrElse(() => throw StateError('Expected the OTP to be resent'));
    enteredCode = null;
    emit(state.copyWith(isResendingCode: false, seconds: VerifyOtpStates.resendCooldownSeconds, activeContinueButton: false, clearText: true, clearError: true));
    startResendTimer();
  }

  void handleVerificationFailure(Failure failure) {
    final bool isInvalidCode = failure is InvalidOtpFailure;
    if (isInvalidCode) enteredCode = null;

    emit(state.copyWith(isVerifyingCode: false, activeContinueButton: isInvalidCode ? false : state.activeContinueButton, clearText: isInvalidCode ? true : state.clearText, errorMessage: failure.message));
  }

  void startResendTimer() {
    if (isClosed) return;

    resendTimer?.cancel();
    resendTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }

      if (state.seconds <= 0) {
        timer.cancel();
        resendTimer = null;
        return;
      }

      final int seconds = state.seconds - 1;
      emit(state.copyWith(seconds: seconds));
      if (seconds == 0) {
        timer.cancel();
        resendTimer = null;
      }
    });
  }
}
