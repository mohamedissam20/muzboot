import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/start_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:url_launcher/url_launcher.dart';

class OAuthAccessHandler {
  final AccountAccessCubit cubit;
  final StartOAuthSignInUseCase startOAuthSignInUseCase;
  final CompleteOAuthSignInUseCase completeOAuthSignInUseCase;
  final CancelOAuthSignInUseCase cancelOAuthSignInUseCase;

  CancelToken? activeCancelToken;
  bool hasProcessedCallback = false;
  bool isCompletingCallback = false;
  bool acceptsOAuthCallback = false;

  OAuthAccessHandler({
    required this.cubit,
    required this.startOAuthSignInUseCase,
    required this.completeOAuthSignInUseCase,
    required this.cancelOAuthSignInUseCase,
  });

  Future<void> startSignIn({required OAuthProvider provider}) async {
    if (cubit.isClosed ||
        cubit.state.isBusy ||
        cubit.state.status == AccountAccessStatus.oauthWaiting) {
      return;
    }
    hasProcessedCallback = false;
    cubit.emitWorking(message: 'Opening secure sign-in');
    final Either<Failure, OAuthAuthorizationRequestEntity> requestResult =
        await startOAuthSignInUseCase.call(
          provider: provider,
          redirectUri: SupabaseRestConfiguration.authCallbackUrl,
        );
    if (cubit.isClosed) return;
    if (requestResult.isLeft()) {
      final Failure failure = requestResult.swap().getOrElse(
        () => throw StateError('Expected OAuth start failure'),
      );
      cubit.emitFailure(message: failure.message);
      showToast(text: failure.toastMessage, state: ToastStates.error);
      return;
    }

    final OAuthAuthorizationRequestEntity request = requestResult.getOrElse(
      () => throw StateError('Expected OAuth authorization URI'),
    );
    acceptsOAuthCallback = true;
    cubit.emitOAuthWaiting();
    try {
      final bool launched = await launchUrl(
        request.authorizationUri,
        mode: LaunchMode.externalApplication,
      );
      if (cubit.isClosed ||
          cubit.state.status != AccountAccessStatus.oauthWaiting) {
        return;
      }
      if (!launched) {
        acceptsOAuthCallback = false;
        await cancelPendingSignIn();
        const String message =
            'Could not open the sign-in page. Please try again.';
        cubit.emitFailure(message: message);
        showToast(text: message, state: ToastStates.error);
      }
    } catch (error, stackTrace) {
      if (cubit.isClosed ||
          cubit.state.status != AccountAccessStatus.oauthWaiting) {
        return;
      }
      acceptsOAuthCallback = false;
      await cancelPendingSignIn();
      if (cubit.isClosed ||
          cubit.state.status != AccountAccessStatus.oauthWaiting) {
        return;
      }
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      cubit.emitFailure(message: failure.message);
      showToast(text: failure.toastMessage, state: ToastStates.error);
    }
  }

  Future<void> completeFromCallback({
    required Uri uri,
    required bool isInitial,
  }) async {
    if (cubit.isClosed ||
        isCompletingCallback ||
        (!acceptsOAuthCallback && !isInitial) ||
        hasProcessedCallback ||
        cubit.state.status == AccountAccessStatus.working ||
        cubit.state.status == AccountAccessStatus.ready ||
        cubit.state.status == AccountAccessStatus.profileRequired ||
        (cubit.state.status == AccountAccessStatus.signedOut && !isInitial)) {
      return;
    }
    hasProcessedCallback = true;
    isCompletingCallback = true;
    try {
      final String? errorCode = uri.queryParameters['error'];
      final String? code = uri.queryParameters['code'];
      final String? state = uri.queryParameters['state'];
      if (errorCode != null || code == null || state == null) {
        await cancelPendingSignIn();
        if (cubit.isClosed) return;
        const String message =
            'Sign-in was canceled or could not be completed.';
        cubit.emitFailure(message: message);
        showToast(text: message, state: ToastStates.error);
        return;
      }

      cubit.emitWorking(message: 'Finishing secure sign-in');
      activeCancelToken?.cancel();
      activeCancelToken = CancelToken();
      final Either<Failure, AuthenticatedAccountEntity> result =
          await completeOAuthSignInUseCase.call(
            callback: OAuthCallbackEntity(code: code, state: state),
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected OAuth completion failure'),
        );
        cubit.emitFailure(message: failure.message);
        showToast(text: failure.toastMessage, state: ToastStates.error);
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
      acceptsOAuthCallback = false;
      isCompletingCallback = false;
    }
  }

  Future<void> cancelSignIn() async {
    if (cubit.isClosed) return;
    acceptsOAuthCallback = false;
    activeCancelToken?.cancel();
    await cancelPendingSignIn();
    if (!cubit.isClosed) {
      const String message = 'Sign-in was canceled.';
      cubit.emitFailure(message: message);
      showToast(text: message, state: ToastStates.warning);
    }
  }

  Future<void> cancelPendingSignIn() async {
    final Either<Failure, Unit> result = await cancelOAuthSignInUseCase.call();
    if (result.isLeft() && !cubit.isClosed) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected OAuth cleanup failure'),
      );
      showToast(text: failure.toastMessage, state: ToastStates.warning);
    }
  }

  void dispose() {
    acceptsOAuthCallback = false;
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
