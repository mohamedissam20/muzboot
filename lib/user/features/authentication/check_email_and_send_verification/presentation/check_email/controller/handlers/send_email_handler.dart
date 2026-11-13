import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../../domain/use_cases/send_email_verification_use_case.dart';
import '../check_email_cubit.dart';

class SendEmailHandler {
  final CheckMailCubit cubit;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;

  CancelToken? cancelToken;

  SendEmailHandler(this.cubit, {required this.sendEmailVerificationUseCase});

  Future<void> sendMessage({required String email}) async {
    final String normalizedEmail = email.trim();
    final String rateLimitKey = normalizedEmail.toLowerCase();
    if (cubit.isClosed ||
        cancelToken != null ||
        normalizedEmail.isEmpty ||
        cubit.state.seconds > 0) {
      return;
    }

    cubit.emit(
      cubit.state.copyWith(
        startLoading: true,
        activeContinueButton: false,
        clearError: true,
      ),
    );

    final int sentCount = AppConstants.verifiedEmailTimes[rateLimitKey] ?? 0;
    if (sentCount >= 5) {
      fail('You have sent 5 verification codes to this email');
      return;
    }

    cancelToken?.cancel('Replacing previous email verification request');
    cancelToken = CancelToken();

    try {
      final Either<Failure, String> result = await sendEmailVerificationUseCase
          .call(email: normalizedEmail, cancelToken: cancelToken!);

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
      AppConstants.verifiedEmailTimes[rateLimitKey] = sentCount + 1;
      showToast(text: code, state: ToastStates.success);
      cubit.emit(
        cubit.state.copyWith(
          startLoading: false,
          seconds: 30,
          activeContinueButton: false,
          clearError: true,
        ),
      );
      cubit.verificationTimerHandler.startTimer();
    } catch (error, stackTrace) {
      if (!cubit.isClosed && !cancelToken!.isCancelled) {
        fail(FailureMapper.fromObject(error, stackTrace).message);
      }
    } finally {
      cancelToken?.cancel('Email verification request completed');
      cancelToken = null;
    }
  }

  void fail(String message) {
    if (cubit.isClosed) return;
    showToast(text: message, state: ToastStates.error);
    cubit.emit(
      cubit.state.copyWith(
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
