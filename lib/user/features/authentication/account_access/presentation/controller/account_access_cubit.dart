import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/load_remembered_email_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/save_remembered_email_use_case.dart';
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

class AccountAccessCubit extends Cubit<AccountAccessState> {
  final OAuthCallbackStreamAbstraction oauthCallbackDataSource;
  final SupabaseRestConfiguration configuration;
  final LoadRememberedEmailUseCase loadRememberedEmailUseCase;
  final SaveRememberedEmailUseCase saveRememberedEmailUseCase;
  final EmailFormFieldCubit emailFormFieldCubit;
  final PasswordFormFieldCubit passwordFormFieldCubit;
  final PasswordFormFieldCubit confirmPasswordFormFieldCubit;
  final PasswordFormFieldCubit recoveryPasswordFormFieldCubit;

  late final AuthenticationFlowHandler authenticationFlowHandler;
  late final SessionAccessHandler sessionAccessHandler;
  late final OAuthAccessHandler oauthAccessHandler;
  late final PasswordRecoveryHandler passwordRecoveryHandler;
  late final StreamSubscription<Uri> oauthSubscription;

  final TextEditingController phoneController = TextEditingController();
  bool hasEditedEmail = false;
  bool hasChangedRememberMe = false;
  bool hasLoadedRememberedEmail = false;
  Future<void>? rememberedEmailLoading;

  Future<void> handleOAuthCallback({
    required Uri uri,
    required bool isInitial,
  }) => oauthAccessHandler.completeFromCallback(uri: uri, isInitial: isInitial);

  AccountAccessCubit({
    required this.oauthCallbackDataSource,
    required this.configuration,
    required this.loadRememberedEmailUseCase,
    required this.saveRememberedEmailUseCase,
    required this.emailFormFieldCubit,
    required this.passwordFormFieldCubit,
    required this.confirmPasswordFormFieldCubit,
    required this.recoveryPasswordFormFieldCubit,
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
  }) : super(AccountAccessState.initial()) {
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
      (Uri uri) => handleOAuthCallback(uri: uri, isInitial: false),
      onError: (Object error, StackTrace stackTrace) {
        emitFailure(message: 'Could not read the sign-in response.');
        showToast(
          text: 'Could not read the sign-in response. Try again.',
          state: ToastStates.error,
        );
      },
    );
    unawaited(readInitialOAuthCallback());
  }

  Future<void> readInitialOAuthCallback() async {
    final Either<Failure, Uri?> result = await oauthCallbackDataSource
        .getInitialCallbackLink();
    if (isClosed) return;
    if (result.isLeft()) {
      if (state.status == AccountAccessStatus.restoring) {
        sessionAccessHandler.cancelActiveRequest();
        emitStartupFailure('Could not read the sign-in response. Try again.');
        showToast(
          text: 'Could not read the sign-in response. Try again.',
          state: ToastStates.error,
        );
      }
      return;
    }
    final Uri? uri = result.getOrElse(() => null);
    if (uri != null) handleOAuthCallback(uri: uri, isInitial: true);
  }

  @override
  void emit(AccountAccessState state) {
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
    phoneController.dispose();
    await super.close();
    await emailFormFieldCubit.close();
    await passwordFormFieldCubit.close();
    await confirmPasswordFormFieldCubit.close();
    await recoveryPasswordFormFieldCubit.close();
  }

  Future<void> restoreAccount() => sessionAccessHandler.restoreAccount();

  Future<void> loadRememberedEmail() {
    if (hasLoadedRememberedEmail) return Future<void>.value();
    if (rememberedEmailLoading != null) return rememberedEmailLoading!;
    rememberedEmailLoading = loadRememberedEmailOnce();
    return rememberedEmailLoading!;
  }

  Future<void> loadRememberedEmailOnce() async {
    final Either<Failure, String?> result = await loadRememberedEmailUseCase();
    hasLoadedRememberedEmail = true;
    if (isClosed) return;
    if (result.isLeft()) {
      showToast(
        text: 'Could not load the saved email on this device.',
        state: ToastStates.warning,
      );
      return;
    }
    final String? email = result.getOrElse(() => null);
    if (email != null && !hasEditedEmail && !hasChangedRememberMe) {
      emailFormFieldCubit.controller.text = email;
      emit(state.copyWith(isRememberingEmail: true));
    }
  }

  Future<Either<Failure, Unit>> saveRememberedEmail({required String? email}) =>
      saveRememberedEmailUseCase(email: email);

  Future<void> submitEmail() => authenticationFlowHandler.submitEmail();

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

  Future<void> requestPasswordRecoveryFromEmailField() =>
      authenticationFlowHandler.requestPasswordRecoveryFromEmailField();

  Future<void> requestPhoneOtpFromPhoneField() =>
      authenticationFlowHandler.requestPhoneOtpFromPhoneField();

  void markEmailEdited({required String email}) {
    if (emailFormFieldCubit.controller.text == email) hasEditedEmail = true;
  }

  void setCreatingAccount({required bool value}) {
    emit(
      state.copyWith(
        isCreatingAccount: value,
        isPhoneMode: false,
        clearMessage: state.status == AccountAccessStatus.failure,
      ),
    );
  }

  void setPhoneMode({required bool value}) {
    emit(
      state.copyWith(
        isPhoneMode: value,
        clearPhoneError: true,
        clearMessage: state.status == AccountAccessStatus.failure,
      ),
    );
  }

  void setPhoneCountry({
    required String countryKey,
    required String countryCallingCode,
  }) {
    emit(
      state.copyWith(
        selectedCountryKey: countryKey,
        selectedCountryCallingCode: countryCallingCode,
        clearPhoneError: true,
      ),
    );
  }

  void setPhoneError({required String? message}) {
    emit(state.copyWith(phoneError: message, clearPhoneError: message == null));
  }

  void markPhoneEdited({required String phone}) {
    if (phoneController.text != phone) phoneController.text = phone;
    if (state.phoneError != null) setPhoneError(message: null);
  }

  void setRememberingEmail({required bool value}) {
    hasChangedRememberMe = true;
    emit(state.copyWith(isRememberingEmail: value));
  }

  void setResendSeconds({required int value}) {
    emit(state.copyWith(resendSeconds: value));
  }

  void applyAuthenticatedAccount(AuthenticatedAccountEntity account) {
    authenticationFlowHandler.cancelResendCooldown();
    final UserProfileLookupEntity lookup = account.profileLookup;
    final UserProfileEntity? profile = lookup.profile;
    final UserLocationEntity? homeLocation = lookup.homeLocation;
    if (profile != null && homeLocation != null && lookup.isReady) {
      emit(
        state.copyWith(
          status: AccountAccessStatus.ready,
          isSigningOut: false,
          profile: CompletedUserProfileEntity(
            profile: profile,
            homeLocation: homeLocation,
          ),
          clearMessage: true,
          clearChallenge: true,
          clearUserId: true,
          clearProfileLookup: true,
          clearProfile: false,
          clearRemoteRevocationConfirmed: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: AccountAccessStatus.profileRequired,
        isSigningOut: false,
        userId: account.userId,
        profileLookup: lookup,
        clearMessage: true,
        clearChallenge: true,
        clearProfile: true,
        clearRemoteRevocationConfirmed: true,
      ),
    );
  }

  void markProfileReady(CompletedUserProfileEntity profile) {
    emit(
      state.copyWith(
        status: AccountAccessStatus.ready,
        isSigningOut: false,
        profile: profile,
        clearMessage: true,
        clearChallenge: true,
        clearUserId: true,
        clearProfileLookup: true,
      ),
    );
  }

  void emitWorking({
    required String message,
    VerificationChallengeEntity? challenge,
  }) {
    if (challenge == null) authenticationFlowHandler.cancelResendCooldown();
    emit(
      state.copyWith(
        status: AccountAccessStatus.working,
        isSigningOut: false,
        message: message,
        challenge: challenge,
        clearChallenge: challenge == null,
        clearUserId: true,
        clearProfileLookup: true,
        clearProfile: true,
        clearRemoteRevocationConfirmed: true,
      ),
    );
  }

  void emitSigningOut() {
    emit(
      state.copyWith(
        status: AccountAccessStatus.ready,
        isSigningOut: true,
        clearMessage: true,
        clearRemoteRevocationConfirmed: true,
      ),
    );
  }

  void emitSignOutFailed() {
    final CompletedUserProfileEntity? profile = state.profile;
    if (profile == null) {
      emitFailure(message: 'Could not sign out. Try again.');
      return;
    }
    emit(
      state.copyWith(
        status: AccountAccessStatus.ready,
        isSigningOut: false,
        profile: profile,
        clearMessage: true,
        clearChallenge: true,
        clearUserId: true,
        clearProfileLookup: true,
      ),
    );
  }

  void emitFailure({
    required String message,
    VerificationChallengeEntity? challenge,
    bool? isCreatingAccount,
    bool? isPhoneMode,
  }) {
    if (challenge == null) authenticationFlowHandler.cancelResendCooldown();
    emit(
      state.copyWith(
        status: AccountAccessStatus.failure,
        isSigningOut: false,
        message: message,
        challenge: challenge,
        clearChallenge: challenge == null,
        clearUserId: true,
        clearProfileLookup: true,
        clearProfile: true,
        isCreatingAccount: isCreatingAccount,
        isPhoneMode: isPhoneMode,
      ),
    );
  }

  void emitEmailAlreadyExists() {
    emitFailure(
      message: 'An account with this email already exists. Sign in instead.',
      isCreatingAccount: false,
      isPhoneMode: false,
    );
  }

  void emitStartupFailure(String message) {
    authenticationFlowHandler.cancelResendCooldown();
    emit(
      state.copyWith(
        status: AccountAccessStatus.startupFailure,
        message: message,
        clearChallenge: true,
        clearUserId: true,
        clearProfileLookup: true,
        clearProfile: true,
      ),
    );
  }

  void emitVerificationRequired(VerificationChallengeEntity challenge) {
    emit(
      state.copyWith(
        status: AccountAccessStatus.verificationRequired,
        challenge: challenge,
        clearMessage: true,
        clearUserId: true,
        clearProfileLookup: true,
        clearProfile: true,
      ),
    );
    authenticationFlowHandler.startResendCooldown();
  }

  void leaveVerification() {
    authenticationFlowHandler.cancelResendCooldown();
    emitSignedOut();
  }

  void emitOAuthWaiting() {
    emit(
      state.copyWith(
        status: AccountAccessStatus.oauthWaiting,
        clearMessage: true,
        clearChallenge: true,
        clearUserId: true,
        clearProfileLookup: true,
        clearProfile: true,
      ),
    );
  }

  void emitSignedOut({bool? remoteRevocationConfirmed}) {
    authenticationFlowHandler.cancelResendCooldown();
    emit(
      state.copyWith(
        status: AccountAccessStatus.signedOut,
        isSigningOut: false,
        remoteRevocationConfirmed: remoteRevocationConfirmed,
        clearRemoteRevocationConfirmed: remoteRevocationConfirmed == null,
        clearMessage: true,
        clearChallenge: true,
        clearUserId: true,
        clearProfileLookup: true,
        clearProfile: true,
        clearPhoneError: true,
        isCreatingAccount: false,
        isPhoneMode: false,
        resendSeconds: 0,
      ),
    );
  }

  void emitRestoring() {
    authenticationFlowHandler.cancelResendCooldown();
    emit(
      state.copyWith(
        status: AccountAccessStatus.restoring,
        isSigningOut: false,
        clearMessage: true,
        clearChallenge: true,
        clearUserId: true,
        clearProfileLookup: true,
        clearProfile: true,
      ),
    );
  }
}
