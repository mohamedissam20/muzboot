import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_out_account_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';

class SessionAccessHandler {
  final AccountAccessCubit cubit;
  final RestoreAccountAccessUseCase restoreAccountAccessUseCase;
  final SignOutAccountUseCase signOutAccountUseCase;

  CancelToken? activeCancelToken;

  SessionAccessHandler({
    required this.cubit,
    required this.restoreAccountAccessUseCase,
    required this.signOutAccountUseCase,
  });

  Future<void> restoreAccount() async {
    if (cubit.isClosed || cubit.state.isBusy) return;
    cubit.emitRestoring();
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AccountAccessResolutionEntity> result =
          await restoreAccountAccessUseCase.call(
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected account restore failure'),
        );
        cubit.emitStartupFailure(failure.message);
        showToast(text: failure.toastMessage, state: ToastStates.error);
        return;
      }

      final AccountAccessResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected account restore result'),
      );
      final AuthenticatedAccountEntity? account =
          resolution.authenticatedAccount;
      if (account == null) {
        cubit.emitSignedOut(remoteRevocationConfirmed: null);
        return;
      }
      cubit.applyAuthenticatedAccount(account);
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> signOut() async {
    if (cubit.isClosed || cubit.state.isBusy) return;
    cubit.emitSigningOut();
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, SupabaseLogoutResultEntity> result =
          await signOutAccountUseCase.call(cancelToken: activeCancelToken!);
      if (cubit.isClosed) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected sign-out failure'),
        );
        cubit.emitSignOutFailed();
        showToast(text: failure.toastMessage, state: ToastStates.error);
        return;
      }
      final SupabaseLogoutResultEntity logoutResult = result.getOrElse(
        () => throw StateError('Expected sign-out result'),
      );
      cubit.emitSignedOut(
        remoteRevocationConfirmed: logoutResult.remoteRevocationConfirmed,
      );
      if (!logoutResult.remoteRevocationConfirmed) {
        showToast(
          text: 'You are signed out on this device, but remote sign-out was not confirmed.',
          state: ToastStates.warning,
        );
      }
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void cancelActiveRequest() {
    activeCancelToken?.cancel();
  }

  void dispose() {
    cancelActiveRequest();
  }
}
