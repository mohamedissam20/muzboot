import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class AuthenticationFlowHandler {
  final AccountAccessCubit cubit;
  final SignUpWithEmailUseCase signUpWithEmailUseCase;
  final RequestPhoneOtpUseCase requestPhoneOtpUseCase;
  final SignInWithEmailPasswordUseCase signInWithEmailPasswordUseCase;
  final VerifyAccountCodeUseCase verifyAccountCodeUseCase;
  final ResendVerificationCodeUseCase resendVerificationCodeUseCase;

  CancelToken? activeCancelToken;

  AuthenticationFlowHandler({
    required this.cubit,
    required this.signUpWithEmailUseCase,
    required this.requestPhoneOtpUseCase,
    required this.signInWithEmailPasswordUseCase,
    required this.verifyAccountCodeUseCase,
    required this.resendVerificationCodeUseCase,
  });

  bool get isBusy => cubit.state is AccountAccessWorking;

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
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected email-signup failure'),
              )
              .message,
        );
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
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected phone OTP request failure'),
              )
              .message,
        );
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

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Signing in');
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
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected email sign-in failure'),
              )
              .message,
        );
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
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected verification failure'),
              )
              .message,
          challenge: challenge,
        );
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
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Requesting another code', challenge: challenge);
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, Unit> result = await resendVerificationCodeUseCase
          .call(challenge: challenge, cancelToken: activeCancelToken!);
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(() => throw StateError('Expected code-resend failure'))
              .message,
          challenge: challenge,
        );
        return;
      }
      cubit.emitVerificationRequired(challenge);
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
