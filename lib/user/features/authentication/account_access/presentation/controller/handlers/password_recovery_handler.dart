import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class PasswordRecoveryHandler {
  final AccountAccessCubit cubit;
  final RequestPasswordRecoveryUseCase requestPasswordRecoveryUseCase;
  final CompletePasswordRecoveryUseCase completePasswordRecoveryUseCase;

  CancelToken? activeCancelToken;

  PasswordRecoveryHandler({
    required this.cubit,
    required this.requestPasswordRecoveryUseCase,
    required this.completePasswordRecoveryUseCase,
  });

  bool get isBusy => cubit.state is AccountAccessWorking;

  Future<void> requestRecovery({required String email}) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Sending password reset code');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, VerificationChallengeEntity> result =
          await requestPasswordRecoveryUseCase.call(
            email: email,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected recovery request failure'),
              )
              .message,
        );
        return;
      }
      cubit.emitVerificationRequired(
        result.getOrElse(
          () => throw StateError('Expected a password recovery challenge'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> completeRecovery({
    required VerificationChallengeEntity challenge,
    required String code,
    required String newPassword,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Updating password', challenge: challenge);
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await completePasswordRecoveryUseCase.call(
            challenge: challenge,
            code: code,
            newPassword: newPassword,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected password recovery failure'),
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

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
