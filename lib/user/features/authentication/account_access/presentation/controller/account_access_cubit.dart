import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_out_account_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/start_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/authentication_flow_handler.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/oauth_access_handler.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/password_recovery_handler.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/session_access_handler.dart';

class AccountAccessCubit extends Cubit<AccountAccessStates> {
  final OAuthCallbackStreamAbstraction oauthCallbackDataSource;
  final SupabaseRestConfiguration configuration;

  late final AuthenticationFlowHandler authenticationFlowHandler;
  late final SessionAccessHandler sessionAccessHandler;
  late final OAuthAccessHandler oauthAccessHandler;
  late final PasswordRecoveryHandler passwordRecoveryHandler;
  late final StreamSubscription<Uri> oauthSubscription;

  AccountAccessCubit({
    required this.oauthCallbackDataSource,
    required this.configuration,
    required SignUpWithEmailUseCase signUpWithEmailUseCase,
    required RequestPhoneOtpUseCase requestPhoneOtpUseCase,
    required SignInWithEmailPasswordUseCase signInWithEmailPasswordUseCase,
    required VerifyAccountCodeUseCase verifyAccountCodeUseCase,
    required ResendVerificationCodeUseCase resendVerificationCodeUseCase,
    required RestoreAccountAccessUseCase restoreAccountAccessUseCase,
    required SignOutAccountUseCase signOutAccountUseCase,
    required StartOAuthSignInUseCase startOAuthSignInUseCase,
    required CompleteOAuthSignInUseCase completeOAuthSignInUseCase,
    required CancelOAuthSignInUseCase cancelOAuthSignInUseCase,
    required RequestPasswordRecoveryUseCase requestPasswordRecoveryUseCase,
    required CompletePasswordRecoveryUseCase completePasswordRecoveryUseCase,
  }) : super(const AccountAccessInitial()) {
    authenticationFlowHandler = AuthenticationFlowHandler(
      cubit: this,
      signUpWithEmailUseCase: signUpWithEmailUseCase,
      requestPhoneOtpUseCase: requestPhoneOtpUseCase,
      signInWithEmailPasswordUseCase: signInWithEmailPasswordUseCase,
      verifyAccountCodeUseCase: verifyAccountCodeUseCase,
      resendVerificationCodeUseCase: resendVerificationCodeUseCase,
    );
    sessionAccessHandler = SessionAccessHandler(
      cubit: this,
      restoreAccountAccessUseCase: restoreAccountAccessUseCase,
      signOutAccountUseCase: signOutAccountUseCase,
    );
    oauthAccessHandler = OAuthAccessHandler(
      cubit: this,
      startOAuthSignInUseCase: startOAuthSignInUseCase,
      completeOAuthSignInUseCase: completeOAuthSignInUseCase,
      cancelOAuthSignInUseCase: cancelOAuthSignInUseCase,
    );
    passwordRecoveryHandler = PasswordRecoveryHandler(
      cubit: this,
      requestPasswordRecoveryUseCase: requestPasswordRecoveryUseCase,
      completePasswordRecoveryUseCase: completePasswordRecoveryUseCase,
    );
    oauthSubscription = oauthCallbackDataSource.callbackLinks.listen(
      (Uri uri) => handleOAuthCallback(uri: uri),
      onError: (Object error, StackTrace stackTrace) {
        emitFailure(message: 'Could not read the sign-in response.');
      },
    );
    unawaited(readInitialOAuthCallback());
  }

  Future<void> readInitialOAuthCallback() async {
    final Either<Failure, Uri?> result = await oauthCallbackDataSource
        .getInitialCallbackLink();
    if (isClosed) return;
    if (result.isLeft()) {
      if (state is AccountAccessRestoring) {
        sessionAccessHandler.cancelActiveRequest();
        emitStartupFailure('Could not read the sign-in response. Try again.');
      }
      return;
    }
    final Uri? uri = result.getOrElse(() => null);
    if (uri != null) handleOAuthCallback(uri: uri);
  }

  @override
  void emit(AccountAccessStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await oauthSubscription.cancel();
    authenticationFlowHandler.dispose();
    sessionAccessHandler.dispose();
    oauthAccessHandler.dispose();
    passwordRecoveryHandler.dispose();
    await super.close();
  }

  Future<void> restoreAccount() => sessionAccessHandler.restoreAccount();

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) => authenticationFlowHandler.signUpWithEmail(
    email: email,
    password: password,
  );

  Future<void> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
  }) => authenticationFlowHandler.requestPhoneOtp(
    phone: phone,
    createUser: createUser,
    countryCode: countryCode,
    countryKey: countryKey,
  );

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) => authenticationFlowHandler.signInWithEmailPassword(
    email: email,
    password: password,
  );

  Future<void> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
  }) => authenticationFlowHandler.verifyCode(challenge: challenge, code: code);

  Future<void> resendCode({required VerificationChallengeEntity challenge}) =>
      authenticationFlowHandler.resendCode(challenge: challenge);

  Future<void> startOAuthSignIn({required OAuthProvider provider}) =>
      oauthAccessHandler.startSignIn(provider: provider);

  Future<void> cancelOAuthSignIn() => oauthAccessHandler.cancelSignIn();

  Future<void> requestPasswordRecovery({required String email}) =>
      passwordRecoveryHandler.requestRecovery(email: email);

  Future<void> completePasswordRecovery({
    required VerificationChallengeEntity challenge,
    required String code,
    required String newPassword,
  }) => passwordRecoveryHandler.completeRecovery(
    challenge: challenge,
    code: code,
    newPassword: newPassword,
  );

  Future<void> signOut() => sessionAccessHandler.signOut();

  void handleOAuthCallback({required Uri uri}) {
    if (!configuration.isConfigured) return;
    final Uri callbackUri = Uri.parse(
      SupabaseRestConfiguration.authCallbackUrl,
    );
    if (uri.scheme != callbackUri.scheme || uri.host != callbackUri.host) {
      return;
    }
    if (uri.path != callbackUri.path) return;
    if (state is AccountAccessRestoring) {
      sessionAccessHandler.cancelActiveRequest();
      emit(const AccountAccessInitial());
    }
    oauthAccessHandler.completeFromCallback(uri: uri);
  }

  void applyAuthenticatedAccount(AuthenticatedAccountEntity account) {
    final UserProfileLookupEntity lookup = account.profileLookup;
    final UserProfileEntity? profile = lookup.profile;
    final UserLocationEntity? homeLocation = lookup.homeLocation;
    if (profile != null && homeLocation != null && lookup.isReady) {
      emit(
        AccountAccessReady(
          profile: CompletedUserProfileEntity(
            profile: profile,
            homeLocation: homeLocation,
          ),
        ),
      );
      return;
    }
    emit(
      AccountAccessProfileRequired(
        userId: account.userId,
        profileLookup: lookup,
      ),
    );
  }

  void markProfileReady(CompletedUserProfileEntity profile) {
    emit(AccountAccessReady(profile: profile));
  }

  void emitWorking({
    required String message,
    VerificationChallengeEntity? challenge,
  }) {
    emit(AccountAccessWorking(message: message, challenge: challenge));
  }

  void emitFailure({
    required String message,
    VerificationChallengeEntity? challenge,
  }) {
    emit(AccountAccessFailure(message: message, challenge: challenge));
  }

  void emitStartupFailure(String message) {
    emit(AccountAccessStartupFailure(message: message));
  }

  void emitVerificationRequired(VerificationChallengeEntity challenge) {
    emit(AccountAccessVerificationRequired(challenge: challenge));
  }

  void leaveVerification() {
    emit(const AccountAccessSignedOut(remoteRevocationConfirmed: null));
  }

  void emitOAuthWaiting() {
    emit(const AccountAccessOAuthWaiting());
  }

  void emitSignedOut({required bool? remoteRevocationConfirmed}) {
    emit(
      AccountAccessSignedOut(
        remoteRevocationConfirmed: remoteRevocationConfirmed,
      ),
    );
  }
}
