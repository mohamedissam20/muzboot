import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';

import '../check_phone_cubit.dart';

class CheckPhoneHandler {
  final CheckPhoneCubit cubit;
  final SendPhoneVerificationUseCase sendWhatsappVerificationUseCase;

  Timer? timer;
  CancelToken? cancelToken;

  CheckPhoneHandler(
    this.cubit, {
    required this.sendWhatsappVerificationUseCase,
  });

  void startTimer() {
    if (cubit.isClosed) return;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (cubit.isClosed) {
        timer.cancel();
        return;
      }
      if (cubit.state.seconds > 0) {
        cubit.emitCheckPhoneState(
          cubit.state.copyWith(seconds: cubit.state.seconds - 1),
        );
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> sendMessage({required String phone}) async {
    final String normalizedPhone = phone.trim();
    if (cubit.isClosed ||
        cancelToken != null ||
        normalizedPhone.isEmpty ||
        cubit.state.seconds > 0) {
      return;
    }

    cubit.emitCheckPhoneState(
      cubit.state.copyWith(
        startLoading: true,
        activeContinueButton: false,
        clearError: true,
      ),
    );

    final int sentCount = AppConstants.verifiedPhoneTimes[normalizedPhone] ?? 0;
    if (sentCount >= 5) {
      fail('You have sent 5 verification codes to this phone');
      return;
    }

    cancelToken?.cancel('Replacing previous phone verification request');
    cancelToken = CancelToken();

    try {
      final Either<Failure, String> result =
          await sendWhatsappVerificationUseCase.call(
            fullPhoneNumberWithPlusAndCountryKey: normalizedPhone,
            cancelToken: cancelToken!,
          );

      if (cubit.isClosed || cancelToken!.isCancelled) return;

      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw Exception(),
        );
        fail(failure.message);
        return;
      }

      final String code = result.getOrElse(() => throw Exception());
      cubit.verificationCodeChallenge.issue(code);
      cubit.myCode = null;
      cubit.clearText = true;
      AppConstants.verifiedPhoneTimes[normalizedPhone] = sentCount + 1;
      showToast(text: code, state: ToastStates.success);
      cubit.emitCheckPhoneState(
        cubit.state.copyWith(
          startLoading: false,
          seconds: 30,
          activeContinueButton: false,
          clearError: true,
        ),
      );
      startTimer();
    } catch (error, stackTrace) {
      if (!cubit.isClosed && !cancelToken!.isCancelled) {
        fail(FailureMapper.fromObject(error, stackTrace).message);
      }
    } finally {
      cancelToken?.cancel('Phone verification request completed');
      cancelToken = null;
    }
  }

  void fail(String message) {
    if (cubit.isClosed) return;
    showToast(text: message, state: ToastStates.error);
    cubit.emitCheckPhoneState(
      cubit.state.copyWith(
        startLoading: false,
        seconds: 0,
        errorMessage: message,
      ),
    );
  }

  void submitCode(String code) {
    if (cubit.isClosed || cubit.state.startLoading) return;

    cubit.emitCheckPhoneState(
      cubit.state.copyWith(startLoading: true, clearError: true),
    );
    if (cubit.verificationCodeChallenge.verify(code)) {
      cubit.emitSuccessState();
    } else {
      const message = 'Invalid or expired code';
      showToast(text: message, state: ToastStates.error);
      cubit.myCode = null;
      cubit.clearText = true;
      cubit.emitCheckPhoneState(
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
    cubit.emitCheckPhoneState(
      cubit.state.copyWith(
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
