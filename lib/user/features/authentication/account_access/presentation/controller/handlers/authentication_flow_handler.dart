import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/utils/international_phone_number.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';

class AuthenticationFlowHandler {
  final AccountAccessCubit cubit;
  final SignUpWithEmailUseCase signUpWithEmailUseCase;
  final RequestPhoneOtpUseCase requestPhoneOtpUseCase;
  final SignInWithEmailPasswordUseCase signInWithEmailPasswordUseCase;
  final VerifyAccountCodeUseCase verifyAccountCodeUseCase;
  final ResendVerificationCodeUseCase resendVerificationCodeUseCase;

  CancelToken? activeCancelToken;
  Timer? resendTimer;

  AuthenticationFlowHandler({
    required this.cubit,
    required this.signUpWithEmailUseCase,
    required this.requestPhoneOtpUseCase,
    required this.signInWithEmailPasswordUseCase,
    required this.verifyAccountCodeUseCase,
    required this.resendVerificationCodeUseCase,
  });

  bool get isBusy => cubit.state.isBusy;

  bool validateEmailField() {
    if (cubit.emailFormFieldCubit.formKey.currentState?.validate() == true) {
      return true;
    }
    cubit.emailFormFieldCubit.onSubmitInvalidForm();
    return false;
  }

  Future<void> requestPasswordRecoveryFromEmailField() async {
    if (cubit.isClosed || isBusy || !validateEmailField()) return;
    await cubit.requestPasswordRecovery(
      email: cubit.emailFormFieldCubit.controller.text.trim(),
    );
  }

  bool validateEmailForm() {
    bool isValid = validateEmailField();
    if (cubit.passwordFormFieldCubit.formKey.currentState?.validate() != true) {
      cubit.passwordFormFieldCubit.onSubmitInvalidForm();
      isValid = false;
    }
    if (cubit.state.isCreatingAccount &&
        cubit.confirmPasswordFormFieldCubit.formKey.currentState?.validate() !=
            true) {
      cubit.confirmPasswordFormFieldCubit.onSubmitInvalidForm();
      isValid = false;
    }
    return isValid;
  }

  Future<void> submitEmail() async {
    if (cubit.isClosed || isBusy || !validateEmailForm()) return;

    final String email = cubit.emailFormFieldCubit.controller.text.trim();
    final String password = cubit.passwordFormFieldCubit.controller.text;
    if (cubit.state.isCreatingAccount) {
      await signUpWithEmail(email: email, password: password);
      return;
    }

    await cubit.loadRememberedEmail();
    if (cubit.isClosed || isBusy) return;

    cubit.emitWorking(message: 'Signing in');
    final Either<Failure, Unit> saveResult = await cubit.saveRememberedEmail(
      email: cubit.state.isRememberingEmail ? email : null,
    );
    if (saveResult.isLeft()) {
      showToast(
        text: 'Could not save the email on this device.',
        state: ToastStates.warning,
      );
    }
    if (cubit.isClosed) return;
    await completeEmailSignIn(email: email, password: password);
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Sending confirmation code');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, VerificationChallengeEntity> result =
          await signUpWithEmailUseCase.call(
            email: email,
            password: password,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected email-signup failure'),
        );
        if (failure is EmailAlreadyInUseFailure) {
          cubit.emitEmailAlreadyExists();
          showToast(
            text: 'An account with this email already exists. Sign in instead.',
            state: ToastStates.error,
          );
          return;
        }
        cubit.emitFailure(message: failure.message);
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }
      cubit.emitVerificationRequired(
        result.getOrElse(
          () => throw StateError('Expected an email verification challenge'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> completeEmailSignIn({
    required String email,
    required String password,
  }) async {
    if (cubit.isClosed) return;
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await signInWithEmailPasswordUseCase.call(
            email: email,
            password: password,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected email sign-in failure'),
        );
        cubit.emitFailure(message: failure.message);
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }
      cubit.applyAuthenticatedAccount(
        result.getOrElse(
          () => throw StateError('Expected authenticated account data'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> requestPhoneOtpFromPhoneField() async {
    if (cubit.isClosed || isBusy) return;
    final PhoneNumber? parsedPhone = InternationalPhoneNumber.parseMobile(
      value: cubit.phoneController.text,
      countryCode: cubit.state.selectedCountryKey,
    );
    if (parsedPhone == null) {
      cubit.setPhoneError(
        message: 'Enter a valid mobile number for this country.',
      );
      return;
    }
    cubit.setPhoneError(message: null);
    await requestPhoneOtp(
      phone: parsedPhone.international,
      createUser: true,
      countryCode: '+${cubit.state.selectedCountryCallingCode}',
      countryKey: cubit.state.selectedCountryKey,
    );
  }

  Future<void> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Requesting SMS code');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, VerificationChallengeEntity> result =
          await requestPhoneOtpUseCase.call(
            phone: phone,
            createUser: createUser,
            countryCode: countryCode,
            countryKey: countryKey,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected phone OTP request failure'),
        );
        cubit.emitFailure(message: failure.message);
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }
      cubit.emitVerificationRequired(
        result.getOrElse(
          () => throw StateError('Expected a phone verification challenge'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Verifying code', challenge: challenge);
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await verifyAccountCodeUseCase.call(
            challenge: challenge,
            code: code,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected verification failure'),
        );
        cubit.emitFailure(message: failure.message, challenge: challenge);
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }
      cubit.applyAuthenticatedAccount(
        result.getOrElse(
          () => throw StateError('Expected authenticated account data'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> resendCode({
    required VerificationChallengeEntity challenge,
  }) async {
    if (cubit.isClosed || isBusy || cubit.state.resendSeconds > 0) return;
    cubit.emitWorking(message: 'Requesting another code', challenge: challenge);
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, Unit> result = await resendVerificationCodeUseCase
          .call(challenge: challenge, cancelToken: activeCancelToken!);
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected code-resend failure'),
        );
        cubit.emitFailure(message: failure.message, challenge: challenge);
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }
      cubit.emitVerificationRequired(challenge);
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void startResendCooldown() {
    resendTimer?.cancel();
    cubit.setResendSeconds(value: 60);
    resendTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (cubit.isClosed || cubit.state.challenge == null) {
        timer.cancel();
        return;
      }
      final int seconds = cubit.state.resendSeconds;
      if (seconds <= 1) {
        timer.cancel();
        cubit.setResendSeconds(value: 0);
        return;
      }
      cubit.setResendSeconds(value: seconds - 1);
    });
  }

  void cancelResendCooldown() {
    resendTimer?.cancel();
    resendTimer = null;
    if (!cubit.isClosed && cubit.state.resendSeconds != 0) {
      cubit.setResendSeconds(value: 0);
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
    cancelResendCooldown();
  }
}
