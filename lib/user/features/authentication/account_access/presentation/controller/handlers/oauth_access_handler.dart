import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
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

  OAuthAccessHandler({
    required this.cubit,
    required this.startOAuthSignInUseCase,
    required this.completeOAuthSignInUseCase,
    required this.cancelOAuthSignInUseCase,
  });

  Future<void> startSignIn({required OAuthProvider provider}) async {
    if (cubit.isClosed ||
        cubit.state is AccountAccessWorking ||
        cubit.state is AccountAccessOAuthWaiting) {
      return;
    }
    cubit.emitWorking(message: 'Opening secure sign-in');
    final Either<Failure, OAuthAuthorizationRequestEntity> requestResult =
        await startOAuthSignInUseCase.call(
          provider: provider,
          redirectUri: SupabaseRestConfiguration.authCallbackUrl,
        );
    if (cubit.isClosed) return;
    if (requestResult.isLeft()) {
      cubit.emitFailure(
        message: requestResult
            .swap()
            .getOrElse(() => throw StateError('Expected OAuth start failure'))
            .message,
      );
      return;
    }

    final OAuthAuthorizationRequestEntity request = requestResult.getOrElse(
      () => throw StateError('Expected OAuth authorization URI'),
    );
    cubit.emitOAuthWaiting();
    try {
      final bool launched = await launchUrl(
        request.authorizationUri,
        mode: LaunchMode.externalApplication,
      );
      if (cubit.isClosed || cubit.state is! AccountAccessOAuthWaiting) return;
      if (!launched) {
        await cancelPendingSignIn();
        cubit.emitFailure(
          message: 'Could not open the sign-in page. Please try again.',
        );
      }
    } catch (error, stackTrace) {
      await cancelPendingSignIn();
      if (cubit.isClosed) return;
      cubit.emitFailure(
        message: FailureMapper.fromObject(error, stackTrace).message,
      );
    }
  }

  Future<void> completeFromCallback({required Uri uri}) async {
    if (cubit.isClosed || cubit.state is AccountAccessWorking) return;
    final String? errorCode = uri.queryParameters['error'];
    final String? code = uri.queryParameters['code'];
    final String? state = uri.queryParameters['state'];
    if (errorCode != null || code == null || state == null) {
      await cancelPendingSignIn();
      if (cubit.isClosed) return;
      cubit.emitFailure(
        message: 'Sign-in was canceled or could not be completed.',
      );
      return;
    }

    cubit.emitWorking(message: 'Finishing secure sign-in');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await completeOAuthSignInUseCase.call(
            callback: OAuthCallbackEntity(code: code, state: state),
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected OAuth completion failure'),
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

  Future<void> cancelSignIn() async {
    if (cubit.isClosed) return;
    activeCancelToken?.cancel();
    await cancelPendingSignIn();
    if (!cubit.isClosed) {
      cubit.emitFailure(message: 'Sign-in was canceled.');
    }
  }

  Future<void> cancelPendingSignIn() async {
    final Either<Failure, Unit> result = await cancelOAuthSignInUseCase.call();
    if (result.isLeft() && !cubit.isClosed) {
      cubit.emitFailure(
        message: result
            .swap()
            .getOrElse(() => throw StateError('Expected OAuth cleanup failure'))
            .message,
      );
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
