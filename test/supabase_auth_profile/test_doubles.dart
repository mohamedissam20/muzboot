import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

SupabaseSessionEntity testSession({List<String> providers = const ['email']}) =>
    SupabaseSessionEntity(
      accessToken: 'access-test',
      refreshToken: 'refresh-test',
      userId: 'user-test',
      expiresAt: DateTime.utc(2030, 1, 1),
      providers: providers,
    );

UserProfileEntity testProfile({String userId = 'user-test'}) =>
    UserProfileEntity(id: userId, fullName: 'Test User', imageLink: null);

UserLocationEntity testHome({String userId = 'user-test'}) =>
    UserLocationEntity(
      id: 'home-test',
      userId: userId,
      name: 'Home',
      latitude: 30.1,
      longitude: 31.2,
    );

UserProfileLookupEntity testProfileLookup({
  UserProfileEntity? profile,
  UserLocationEntity? homeLocation,
}) => UserProfileLookupEntity(
  profile: profile ?? testProfile(),
  homeLocation: homeLocation ?? testHome(),
);

VerificationChallengeEntity testEmailChallenge({
  VerificationPurpose purpose = VerificationPurpose.emailSignUp,
}) => VerificationChallengeEntity(
  recipient: 'test@example.invalid',
  purpose: purpose,
  countryCode: null,
  countryKey: null,
);

class FakeAccountAccessRepository
    implements AccountAccessRepositoryAbstraction {
  FakeAccountAccessRepository({List<String>? events})
    : events = events ?? <String>[];

  final List<String> events;
  Either<Failure, String?> rememberedEmailResult = const Right(null);
  Either<Failure, Unit> setRememberedEmailResult = const Right(unit);
  Either<Failure, VerificationChallengeEntity> signUpResult = Right(
    testEmailChallenge(),
  );
  Either<Failure, VerificationChallengeEntity> phoneOtpResult = Right(
    VerificationChallengeEntity(
      recipient: '+15555550123',
      purpose: VerificationPurpose.phoneAccess,
      countryCode: '+1',
      countryKey: 'US',
    ),
  );
  Either<Failure, SupabaseSessionEntity> signInResult = Right(testSession());
  Either<Failure, SupabaseSessionEntity> verifyResult = Right(testSession());
  Either<Failure, Unit> resendResult = const Right(unit);
  Either<Failure, OAuthAuthorizationRequestEntity> startOAuthResult = Right(
    OAuthAuthorizationRequestEntity(
      authorizationUri: Uri.parse('https://auth.example.invalid/authorize'),
    ),
  );
  Either<Failure, SupabaseSessionEntity> completeOAuthResult = Right(
    testSession(providers: const ['google']),
  );
  Either<Failure, Unit> cancelOAuthResult = const Right(unit);
  Either<Failure, Unit> requestRecoveryResult = const Right(unit);
  Either<Failure, Unit> updatePasswordResult = const Right(unit);
  String? rememberedEmailWritten;
  String? signUpEmail;
  String? signInEmail;
  String? recoveryEmail;
  String? passwordWritten;
  bool? phoneCreateUser;
  String? verifiedCode;
  VerificationChallengeEntity? verifiedChallenge;
  OAuthCallbackEntity? oauthCallback;
  int phoneRequestCount = 0;

  @override
  Future<Either<Failure, String?>> getRememberedEmail() async {
    events.add('loadRememberedEmail');
    return rememberedEmailResult;
  }

  @override
  Future<Either<Failure, Unit>> setRememberedEmail({
    required String? email,
  }) async {
    events.add('saveRememberedEmail');
    rememberedEmailWritten = email;
    return setRememberedEmailResult;
  }

  @override
  Future<Either<Failure, VerificationChallengeEntity>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    events.add('signUpWithEmail');
    signUpEmail = email;
    return signUpResult;
  }

  @override
  Future<Either<Failure, VerificationChallengeEntity>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) async {
    events.add('requestPhoneOtp');
    phoneRequestCount++;
    phoneCreateUser = createUser;
    return phoneOtpResult;
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    events.add('signInWithEmailPassword');
    signInEmail = email;
    return signInResult;
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  }) async {
    events.add('verifyCode');
    verifiedChallenge = challenge;
    verifiedCode = code;
    return verifyResult;
  }

  @override
  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) async {
    events.add('resendCode');
    return resendResult;
  }

  @override
  Future<Either<Failure, OAuthAuthorizationRequestEntity>> startOAuthSignIn({
    required OAuthProvider provider,
    required String redirectUri,
  }) async {
    events.add('startOAuthSignIn');
    return startOAuthResult;
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> completeOAuthSignIn({
    required OAuthCallbackEntity callback,
    required CancelToken cancelToken,
  }) async {
    events.add('completeOAuthSignIn');
    oauthCallback = callback;
    return completeOAuthResult;
  }

  @override
  Future<Either<Failure, Unit>> cancelOAuthSignIn() async {
    events.add('cancelOAuthSignIn');
    return cancelOAuthResult;
  }

  @override
  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  }) async {
    events.add('requestPasswordRecovery');
    recoveryEmail = email;
    return requestRecoveryResult;
  }

  @override
  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('updatePassword');
    passwordWritten = password;
    return updatePasswordResult;
  }
}

class FakeSupabaseSessionRepository
    implements SupabaseSessionRepositoryAbstraction {
  FakeSupabaseSessionRepository({List<String>? events})
    : events = events ?? <String>[];

  final List<String> events;
  Either<Failure, Unit> persistResult = const Right(unit);
  Either<Failure, SupabaseSessionEntity?> restoreResult = const Right(null);
  Either<Failure, SupabaseSessionEntity> validSessionResult = Right(
    testSession(),
  );
  Either<Failure, Unit> revokeResult = const Right(unit);
  Either<Failure, SupabaseLogoutResultEntity> logoutResult = const Right(
    SupabaseLogoutResultEntity(remoteRevocationConfirmed: true),
  );
  SupabaseSessionEntity? persistedSession;
  SupabaseSessionEntity? revokedSession;
  int persistCalls = 0;
  int revokeCalls = 0;

  @override
  Future<Either<Failure, Unit>> persistSession({
    required SupabaseSessionEntity session,
    required CancelToken cancelToken,
  }) async {
    events.add('persistSession');
    persistCalls++;
    persistedSession = session;
    return persistResult;
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity?>> restoreSession({
    required CancelToken cancelToken,
  }) async {
    events.add('restoreSession');
    return restoreResult;
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> getValidSession({
    required CancelToken cancelToken,
  }) async {
    events.add('getValidSession');
    return validSessionResult;
  }

  @override
  Future<Either<Failure, Unit>> revokeUnpersistedSession({
    required SupabaseSessionEntity session,
  }) async {
    events.add('revokeUnpersistedSession');
    revokeCalls++;
    revokedSession = session;
    return revokeResult;
  }

  @override
  Future<Either<Failure, SupabaseLogoutResultEntity>> logout({
    required CancelToken cancelToken,
  }) async {
    events.add('logout');
    return logoutResult;
  }
}

class FakeUserProfileRepository implements UserProfileRepositoryAbstraction {
  FakeUserProfileRepository({List<String>? events})
    : events = events ?? <String>[];

  final List<String> events;
  Either<Failure, UserProfileLookupEntity> profileResult = Right(
    testProfileLookup(),
  );
  Either<Failure, CompletedUserProfileEntity> completeResult = Right(
    CompletedUserProfileEntity(
      profile: testProfile(),
      homeLocation: testHome(),
    ),
  );
  String? readUserId;
  String? readAccessToken;
  ProfileSetupInputEntity? completedInput;
  int profileCalls = 0;
  int completeCalls = 0;

  @override
  Future<Either<Failure, UserProfileLookupEntity>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('getMyProfile');
    profileCalls++;
    readUserId = userId;
    readAccessToken = accessToken;
    return profileResult;
  }

  @override
  Future<Either<Failure, CompletedUserProfileEntity>> completeMyProfile({
    required String userId,
    required String accessToken,
    required ProfileSetupInputEntity input,
    required CancelToken cancelToken,
  }) async {
    events.add('completeMyProfile');
    completeCalls++;
    readUserId = userId;
    readAccessToken = accessToken;
    completedInput = input;
    return completeResult;
  }
}
