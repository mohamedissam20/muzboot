import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';

enum AccountAccessStatus {
  initial,
  restoring,
  working,
  failure,
  startupFailure,
  verificationRequired,
  profileRequired,
  ready,
  signedOut,
  oauthWaiting,
}

class AccountAccessState extends Equatable {
  final AccountAccessStatus status;
  final String? message;
  final VerificationChallengeEntity? challenge;
  final String? userId;
  final UserProfileLookupEntity? profileLookup;
  final CompletedUserProfileEntity? profile;
  final bool isCreatingAccount;
  final bool isPhoneMode;
  final bool isRememberingEmail;
  final bool isSigningOut;
  final String? phoneError;
  final String selectedCountryKey;
  final String selectedCountryCallingCode;
  final int resendSeconds;
  final bool? remoteRevocationConfirmed;

  const AccountAccessState({
    this.status = AccountAccessStatus.initial,
    this.message,
    this.challenge,
    this.userId,
    this.profileLookup,
    this.profile,
    this.isCreatingAccount = false,
    this.isPhoneMode = false,
    this.isRememberingEmail = false,
    this.isSigningOut = false,
    this.phoneError,
    this.selectedCountryKey = 'EG',
    this.selectedCountryCallingCode = '20',
    this.resendSeconds = 0,
    this.remoteRevocationConfirmed,
  });

  bool get isBusy =>
      status == AccountAccessStatus.working ||
      status == AccountAccessStatus.restoring ||
      status == AccountAccessStatus.oauthWaiting ||
      isSigningOut;

  AccountAccessState copyWith({
    AccountAccessStatus? status,
    String? message,
    bool clearMessage = false,
    VerificationChallengeEntity? challenge,
    bool clearChallenge = false,
    String? userId,
    bool clearUserId = false,
    UserProfileLookupEntity? profileLookup,
    bool clearProfileLookup = false,
    CompletedUserProfileEntity? profile,
    bool clearProfile = false,
    bool? isCreatingAccount,
    bool? isPhoneMode,
    bool? isRememberingEmail,
    bool? isSigningOut,
    String? phoneError,
    bool clearPhoneError = false,
    String? selectedCountryKey,
    String? selectedCountryCallingCode,
    int? resendSeconds,
    bool? remoteRevocationConfirmed,
    bool clearRemoteRevocationConfirmed = false,
  }) {
    return AccountAccessState(
      status: status ?? this.status,
      message: clearMessage ? null : message ?? this.message,
      challenge: clearChallenge ? null : challenge ?? this.challenge,
      userId: clearUserId ? null : userId ?? this.userId,
      profileLookup: clearProfileLookup
          ? null
          : profileLookup ?? this.profileLookup,
      profile: clearProfile ? null : profile ?? this.profile,
      isCreatingAccount: isCreatingAccount ?? this.isCreatingAccount,
      isPhoneMode: isPhoneMode ?? this.isPhoneMode,
      isRememberingEmail: isRememberingEmail ?? this.isRememberingEmail,
      isSigningOut: isSigningOut ?? this.isSigningOut,
      phoneError: clearPhoneError ? null : phoneError ?? this.phoneError,
      selectedCountryKey: selectedCountryKey ?? this.selectedCountryKey,
      selectedCountryCallingCode:
          selectedCountryCallingCode ?? this.selectedCountryCallingCode,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      remoteRevocationConfirmed: clearRemoteRevocationConfirmed
          ? null
          : remoteRevocationConfirmed ?? this.remoteRevocationConfirmed,
    );
  }

  factory AccountAccessState.initial() => const AccountAccessState();

  @override
  List<Object?> get props => [
    status,
    message,
    challenge,
    userId,
    profileLookup,
    profile,
    isCreatingAccount,
    isPhoneMode,
    isRememberingEmail,
    isSigningOut,
    phoneError,
    selectedCountryKey,
    selectedCountryCallingCode,
    resendSeconds,
    remoteRevocationConfirmed,
  ];
}
