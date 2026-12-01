import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

enum VerificationPurpose {
  emailSignUp,
  phoneSignUp,
  phoneSignIn,
  passwordRecovery,
}

enum OAuthProvider { google, apple }

class VerificationChallengeEntity extends Equatable {
  final String recipient;
  final VerificationPurpose purpose;
  final String? countryCode;
  final String? countryKey;

  const VerificationChallengeEntity({
    required this.recipient,
    required this.purpose,
    required this.countryCode,
    required this.countryKey,
  });

  @override
  List<Object?> get props => [recipient, purpose, countryCode, countryKey];
}

class OAuthAuthorizationRequestEntity extends Equatable {
  final Uri authorizationUri;

  const OAuthAuthorizationRequestEntity({required this.authorizationUri});

  @override
  List<Object?> get props => [authorizationUri];
}

class AuthenticatedAccountEntity extends Equatable {
  final String userId;
  final UserProfileLookupEntity profileLookup;

  const AuthenticatedAccountEntity({
    required this.userId,
    required this.profileLookup,
  });

  bool get profileReady => profileLookup.isReady;

  @override
  List<Object?> get props => [userId, profileLookup];
}

class AccountAccessResolutionEntity extends Equatable {
  final AuthenticatedAccountEntity? authenticatedAccount;

  const AccountAccessResolutionEntity({required this.authenticatedAccount});

  bool get isSignedIn => authenticatedAccount != null;

  @override
  List<Object?> get props => [authenticatedAccount];
}

class OAuthCallbackEntity extends Equatable {
  final String code;
  final String state;

  const OAuthCallbackEntity({required this.code, required this.state});

  @override
  List<Object?> get props => [code, state];
}

class AccountAccessSessionEntity extends Equatable {
  final SupabaseSessionEntity session;

  const AccountAccessSessionEntity({required this.session});

  @override
  List<Object?> get props => [session];
}
