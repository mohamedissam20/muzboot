import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart';

import 'test_doubles.dart';

void main() {
  group('Email signup and phone OTP validation', () {
    test(
      'email signup normalizes a valid email and returns a challenge',
      () async {
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository();
        final SignUpWithEmailUseCase useCase = SignUpWithEmailUseCase(
          accountAccessRepositoryAbstraction: accountRepository,
        );

        final Either<Failure, VerificationChallengeEntity> result =
            await useCase.call(
              email: '  TEST@EXAMPLE.INVALID ',
              password: 'password123',
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(accountRepository.signUpEmail, 'test@example.invalid');
        expect(
          result
              .getOrElse(() => throw StateError('Expected challenge'))
              .purpose,
          VerificationPurpose.emailSignUp,
        );
      },
    );

    test('invalid email or short password prevents signup I/O', () async {
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository();
      final SignUpWithEmailUseCase useCase = SignUpWithEmailUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      );

      final Either<Failure, VerificationChallengeEntity> invalidEmail =
          await useCase.call(
            email: 'not-an-email',
            password: 'password123',
            cancelToken: CancelToken(),
          );
      final Either<Failure, VerificationChallengeEntity> shortPassword =
          await useCase.call(
            email: 'test@example.invalid',
            password: 'short',
            cancelToken: CancelToken(),
          );

      expect(invalidEmail.isLeft(), isTrue);
      expect(shortPassword.isLeft(), isTrue);
      expect(accountRepository.events, isEmpty);
    });

    test(
      'existing email remains an explicit duplicate-account failure',
      () async {
        final EmailAlreadyInUseFailure duplicateFailure =
            EmailAlreadyInUseFailure(
              rawError: StateError('synthetic duplicate identity'),
              stackTrace: StackTrace.current,
            );
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository()
              ..signUpResult = Left(duplicateFailure);
        final SignUpWithEmailUseCase useCase = SignUpWithEmailUseCase(
          accountAccessRepositoryAbstraction: accountRepository,
        );

        final Either<Failure, VerificationChallengeEntity> result =
            await useCase.call(
              email: 'test@example.invalid',
              password: 'synthetic-password',
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(duplicateFailure),
        );
      },
    );

    test('invalid phone input prevents OTP request', () async {
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository();
      final RequestPhoneOtpUseCase useCase = RequestPhoneOtpUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      );

      final Either<Failure, VerificationChallengeEntity> result = await useCase
          .call(
            phone: '555-0123',
            createUser: true,
            countryCode: '+1',
            countryKey: 'US',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(accountRepository.phoneRequestCount, 0);
    });
  });

  group('Email sign-in workflow', () {
    test('loads profile and persists session in order', () async {
      final List<String> events = <String>[];
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository(events: events);
      final FakeSupabaseSessionRepository sessionRepository =
          FakeSupabaseSessionRepository(events: events);
      final FakeUserProfileRepository profileRepository =
          FakeUserProfileRepository(events: events);
      profileRepository.profileResult = const Right(
        UserProfileLookupEntity(profile: null, homeLocation: null),
      );
      final SignInWithEmailPasswordUseCase useCase =
          SignInWithEmailPasswordUseCase(
            accountAccessRepositoryAbstraction: accountRepository,
            supabaseSessionRepositoryAbstraction: sessionRepository,
            userProfileRepositoryAbstraction: profileRepository,
          );

      final Either<Failure, AuthenticatedAccountEntity> result = await useCase
          .call(
            email: ' TEST@EXAMPLE.INVALID ',
            password: 'password123',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(accountRepository.signInEmail, 'test@example.invalid');
      expect(events, [
        'signInWithEmailPassword',
        'getMyProfile',
        'persistSession',
      ]);
      expect(sessionRepository.persistedSession, testSession());
      expect(
        result
            .getOrElse(() => throw StateError('Expected account'))
            .profileReady,
        isFalse,
      );
    });

    test('returns credential failure without reading the profile', () async {
      final List<String> events = <String>[];
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository(events: events);
      final InvalidCredentialFailure expectedFailure = InvalidCredentialFailure(
        rawError: StateError('bad credentials'),
        stackTrace: StackTrace.current,
      );
      accountRepository.signInResult = Left(expectedFailure);
      final FakeSupabaseSessionRepository sessionRepository =
          FakeSupabaseSessionRepository(events: events);
      final FakeUserProfileRepository profileRepository =
          FakeUserProfileRepository(events: events);
      final SignInWithEmailPasswordUseCase useCase =
          SignInWithEmailPasswordUseCase(
            accountAccessRepositoryAbstraction: accountRepository,
            supabaseSessionRepositoryAbstraction: sessionRepository,
            userProfileRepositoryAbstraction: profileRepository,
          );

      final Either<Failure, AuthenticatedAccountEntity> result = await useCase
          .call(
            email: 'test@example.invalid',
            password: 'wrong-password',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(expectedFailure),
      );
      expect(events, ['signInWithEmailPassword']);
      expect(profileRepository.profileCalls, 0);
    });

    test('profile read failure revokes an unpersisted session', () async {
      final List<String> events = <String>[];
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository(events: events);
      final FakeSupabaseSessionRepository sessionRepository =
          FakeSupabaseSessionRepository(events: events);
      final UnknownFailure expectedFailure = UnknownFailure(
        message: 'Profile read failed',
      );
      final FakeUserProfileRepository profileRepository =
          FakeUserProfileRepository(events: events)
            ..profileResult = Left(expectedFailure);
      final SignInWithEmailPasswordUseCase useCase =
          SignInWithEmailPasswordUseCase(
            accountAccessRepositoryAbstraction: accountRepository,
            supabaseSessionRepositoryAbstraction: sessionRepository,
            userProfileRepositoryAbstraction: profileRepository,
          );

      final Either<Failure, AuthenticatedAccountEntity> result = await useCase
          .call(
            email: 'test@example.invalid',
            password: 'password123',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(expectedFailure),
      );
      expect(events, [
        'signInWithEmailPassword',
        'getMyProfile',
        'revokeUnpersistedSession',
      ]);
      expect(sessionRepository.persistCalls, 0);
    });

    test(
      'session persistence failure is returned before sign-in succeeds',
      () async {
        final Failure persistenceFailure = UnknownFailure(
          message: 'simulated persistence failure',
          rawError: StateError('secure storage failed'),
          stackTrace: StackTrace.current,
        );
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository();
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository()
              ..persistResult = Left(persistenceFailure);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository();
        final SignInWithEmailPasswordUseCase useCase =
            SignInWithEmailPasswordUseCase(
              accountAccessRepositoryAbstraction: accountRepository,
              supabaseSessionRepositoryAbstraction: sessionRepository,
              userProfileRepositoryAbstraction: profileRepository,
            );

        final Either<Failure, AuthenticatedAccountEntity> result = await useCase
            .call(
              email: 'test@example.invalid',
              password: 'synthetic-password',
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(persistenceFailure),
        );
        expect(profileRepository.profileCalls, 1);
        expect(sessionRepository.persistCalls, 1);
      },
    );
  });

  group('Verification and recovery workflows', () {
    test('malformed verification code stops before Auth request', () async {
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository();
      final VerifyAccountCodeUseCase useCase = VerifyAccountCodeUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
        supabaseSessionRepositoryAbstraction: FakeSupabaseSessionRepository(),
        userProfileRepositoryAbstraction: FakeUserProfileRepository(),
      );

      final Either<Failure, AuthenticatedAccountEntity> result = await useCase
          .call(
            challenge: testEmailChallenge(),
            code: '12ab',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(accountRepository.events, isEmpty);
    });

    test(
      'successful phone verification loads profile then persists session',
      () async {
        final List<String> events = <String>[];
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository(events: events);
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final VerificationChallengeEntity challenge =
            VerificationChallengeEntity(
              recipient: '+15555550123',
              purpose: VerificationPurpose.phoneAccess,
              countryCode: '+1',
              countryKey: 'US',
            );
        final VerifyAccountCodeUseCase useCase = VerifyAccountCodeUseCase(
          accountAccessRepositoryAbstraction: accountRepository,
          supabaseSessionRepositoryAbstraction: sessionRepository,
          userProfileRepositoryAbstraction: profileRepository,
        );

        final Either<Failure, AuthenticatedAccountEntity> result = await useCase
            .call(
              challenge: challenge,
              code: ' 123456 ',
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(accountRepository.verifiedChallenge, challenge);
        expect(accountRepository.verifiedCode, '123456');
        expect(events, ['verifyCode', 'getMyProfile', 'persistSession']);
      },
    );

    test(
      'server rejection of a wrong or expired code prevents profile lookup',
      () async {
        final InvalidOtpFailure invalidOtpFailure = InvalidOtpFailure(
          rawError: StateError('synthetic invalid OTP'),
          stackTrace: StackTrace.current,
        );
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository()
              ..verifyResult = Left(invalidOtpFailure);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository();
        final VerifyAccountCodeUseCase useCase = VerifyAccountCodeUseCase(
          accountAccessRepositoryAbstraction: accountRepository,
          supabaseSessionRepositoryAbstraction: FakeSupabaseSessionRepository(),
          userProfileRepositoryAbstraction: profileRepository,
        );

        final Either<Failure, AuthenticatedAccountEntity> result = await useCase
            .call(
              challenge: testEmailChallenge(),
              code: '123456',
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(invalidOtpFailure),
        );
        expect(profileRepository.profileCalls, 0);
      },
    );

    test('recovery rejects wrong challenge, malformed code, and short password locally', () async {
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository();
      final CompletePasswordRecoveryUseCase useCase =
          CompletePasswordRecoveryUseCase(
            accountAccessRepositoryAbstraction: accountRepository,
            supabaseSessionRepositoryAbstraction:
                FakeSupabaseSessionRepository(),
            userProfileRepositoryAbstraction: FakeUserProfileRepository(),
          );

      final Either<Failure, AuthenticatedAccountEntity> wrongPurpose =
          await useCase.call(
            challenge: testEmailChallenge(),
            code: '123456',
            newPassword: 'synthetic-password',
            cancelToken: CancelToken(),
          );
      final Either<Failure, AuthenticatedAccountEntity> malformedCode =
          await useCase.call(
            challenge: testEmailChallenge(
              purpose: VerificationPurpose.passwordRecovery,
            ),
            code: '12xx',
            newPassword: 'synthetic-password',
            cancelToken: CancelToken(),
          );
      final Either<Failure, AuthenticatedAccountEntity> shortPassword =
          await useCase.call(
            challenge: testEmailChallenge(
              purpose: VerificationPurpose.passwordRecovery,
            ),
            code: '123456',
            newPassword: 'short',
            cancelToken: CancelToken(),
          );

      expect(wrongPurpose.isLeft(), isTrue);
      expect(malformedCode.isLeft(), isTrue);
      expect(shortPassword.isLeft(), isTrue);
      expect(accountRepository.events, isEmpty);
    });

    test(
      'recovery refuses an OAuth-only identity and revokes temporary session',
      () async {
        final List<String> events = <String>[];
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository(events: events)
              ..verifyResult = Right(testSession(providers: const ['google']));
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final CompletePasswordRecoveryUseCase useCase =
            CompletePasswordRecoveryUseCase(
              accountAccessRepositoryAbstraction: accountRepository,
              supabaseSessionRepositoryAbstraction: sessionRepository,
              userProfileRepositoryAbstraction: profileRepository,
            );

        final Either<Failure, AuthenticatedAccountEntity> result = await useCase
            .call(
              challenge: testEmailChallenge(
                purpose: VerificationPurpose.passwordRecovery,
              ),
              code: '123456',
              newPassword: 'new-password-123',
              cancelToken: CancelToken(),
            );

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          isA<OperationNotAllowedFailure>(),
        );
        expect(events, ['verifyCode', 'revokeUnpersistedSession']);
        expect(accountRepository.passwordWritten, isNull);
      },
    );

    test(
      'successful recovery updates password before loading and persisting',
      () async {
        final List<String> events = <String>[];
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository(events: events);
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final CompletePasswordRecoveryUseCase useCase =
            CompletePasswordRecoveryUseCase(
              accountAccessRepositoryAbstraction: accountRepository,
              supabaseSessionRepositoryAbstraction: sessionRepository,
              userProfileRepositoryAbstraction: profileRepository,
            );

        final Either<Failure, AuthenticatedAccountEntity> result = await useCase
            .call(
              challenge: testEmailChallenge(
                purpose: VerificationPurpose.passwordRecovery,
              ),
              code: '123456',
              newPassword: 'new-password-123',
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(accountRepository.passwordWritten, 'new-password-123');
        expect(events, [
          'verifyCode',
          'updatePassword',
          'getMyProfile',
          'persistSession',
        ]);
      },
    );

    test(
      'password update failure revokes temporary recovery session',
      () async {
        final List<String> events = <String>[];
        final Failure updateFailure = UnknownFailure(
          message: 'simulated password update failure',
          rawError: StateError('update rejected'),
          stackTrace: StackTrace.current,
        );
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository(events: events)
              ..updatePasswordResult = Left(updateFailure);
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final CompletePasswordRecoveryUseCase useCase =
            CompletePasswordRecoveryUseCase(
              accountAccessRepositoryAbstraction: accountRepository,
              supabaseSessionRepositoryAbstraction: sessionRepository,
              userProfileRepositoryAbstraction: profileRepository,
            );

        final Either<Failure, AuthenticatedAccountEntity> result = await useCase
            .call(
              challenge: testEmailChallenge(
                purpose: VerificationPurpose.passwordRecovery,
              ),
              code: '123456',
              newPassword: 'synthetic-password',
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(updateFailure),
        );
        expect(events, <String>[
          'verifyCode',
          'updatePassword',
          'revokeUnpersistedSession',
        ]);
        expect(profileRepository.profileCalls, 0);
        expect(sessionRepository.persistCalls, 0);
      },
    );
  });

  group('OAuth and session restoration workflows', () {
    test(
      'OAuth profile failure revokes the session before returning failure',
      () async {
        final List<String> events = <String>[];
        final FakeAccountAccessRepository accountRepository =
            FakeAccountAccessRepository(events: events);
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final UnknownFailure expectedFailure = UnknownFailure(
          message: 'Profile unavailable',
        );
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events)
              ..profileResult = Left(expectedFailure);
        final CompleteOAuthSignInUseCase useCase = CompleteOAuthSignInUseCase(
          accountAccessRepositoryAbstraction: accountRepository,
          supabaseSessionRepositoryAbstraction: sessionRepository,
          userProfileRepositoryAbstraction: profileRepository,
        );

        final Either<Failure, AuthenticatedAccountEntity> result = await useCase
            .call(
              callback: const OAuthCallbackEntity(
                code: 'code-test',
                state: 'state-test',
              ),
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(expectedFailure),
        );
        expect(events, [
          'completeOAuthSignIn',
          'getMyProfile',
          'revokeUnpersistedSession',
        ]);
      },
    );

    test('OAuth success loads the profile and persists the session', () async {
      final List<String> events = <String>[];
      final FakeAccountAccessRepository accountRepository =
          FakeAccountAccessRepository(events: events);
      final FakeSupabaseSessionRepository sessionRepository =
          FakeSupabaseSessionRepository(events: events);
      final FakeUserProfileRepository profileRepository =
          FakeUserProfileRepository(events: events);
      final CompleteOAuthSignInUseCase useCase = CompleteOAuthSignInUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
        supabaseSessionRepositoryAbstraction: sessionRepository,
        userProfileRepositoryAbstraction: profileRepository,
      );

      final Either<Failure, AuthenticatedAccountEntity> result = await useCase
          .call(
            callback: const OAuthCallbackEntity(
              code: 'synthetic-code',
              state: 'synthetic-state',
            ),
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(events, <String>[
        'completeOAuthSignIn',
        'getMyProfile',
        'persistSession',
      ]);
    });

    test(
      'restore returns signed-out resolution when no refresh session exists',
      () async {
        final List<String> events = <String>[];
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final RestoreAccountAccessUseCase useCase = RestoreAccountAccessUseCase(
          supabaseSessionRepositoryAbstraction: sessionRepository,
          userProfileRepositoryAbstraction: profileRepository,
        );

        final Either<Failure, AccountAccessResolutionEntity> result =
            await useCase.call(cancelToken: CancelToken());

        expect(result.isRight(), isTrue);
        expect(
          result
              .getOrElse(() => throw StateError('Expected resolution'))
              .isSignedIn,
          isFalse,
        );
        expect(events, ['restoreSession']);
      },
    );

    test(
      'restore loads current profile when a saved session refreshes',
      () async {
        final List<String> events = <String>[];
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events)
              ..restoreResult = Right(testSession());
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final RestoreAccountAccessUseCase useCase = RestoreAccountAccessUseCase(
          supabaseSessionRepositoryAbstraction: sessionRepository,
          userProfileRepositoryAbstraction: profileRepository,
        );

        final Either<Failure, AccountAccessResolutionEntity> result =
            await useCase.call(cancelToken: CancelToken());

        expect(result.isRight(), isTrue);
        expect(
          result
              .getOrElse(() => throw StateError('Expected resolution'))
              .authenticatedAccount
              ?.userId,
          'user-test',
        );
        expect(events, <String>['restoreSession', 'getMyProfile']);
      },
    );
  });

  group('Profile completion validation', () {
    test(
      'invalid name or coordinates prevents profile repository writes',
      () async {
        final List<String> events = <String>[];
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final CompleteMyProfileUseCase useCase = CompleteMyProfileUseCase(
          userProfileRepositoryAbstraction: profileRepository,
          supabaseSessionRepositoryAbstraction: sessionRepository,
        );

        final Either<Failure, CompletedUserProfileEntity> emptyName =
            await useCase.call(
              input: const ProfileSetupInputEntity(
                fullName: '   ',
                latitude: 30,
                longitude: 31,
                imagePath: null,
                imageMimeType: null,
              ),
              cancelToken: CancelToken(),
            );
        final Either<Failure, CompletedUserProfileEntity> invalidCoordinates =
            await useCase.call(
              input: const ProfileSetupInputEntity(
                fullName: 'Test User',
                latitude: double.nan,
                longitude: 31,
                imagePath: null,
                imageMimeType: null,
              ),
              cancelToken: CancelToken(),
            );

        expect(emptyName.isLeft(), isTrue);
        expect(invalidCoordinates.isLeft(), isTrue);
        expect(events, isEmpty);
        expect(profileRepository.completeCalls, 0);
      },
    );

    test(
      'valid profile input uses the current Auth session owner and token',
      () async {
        final List<String> events = <String>[];
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository(events: events);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository(events: events);
        final CompleteMyProfileUseCase useCase = CompleteMyProfileUseCase(
          userProfileRepositoryAbstraction: profileRepository,
          supabaseSessionRepositoryAbstraction: sessionRepository,
        );

        final Either<Failure, CompletedUserProfileEntity> result = await useCase
            .call(
              input: const ProfileSetupInputEntity(
                fullName: ' Test User ',
                latitude: 30.1,
                longitude: 31.2,
                imagePath: null,
                imageMimeType: null,
              ),
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(events, ['getValidSession', 'completeMyProfile']);
        expect(profileRepository.readUserId, 'user-test');
        expect(profileRepository.readAccessToken, 'access-test');
        expect(profileRepository.completedInput?.fullName, 'Test User');
      },
    );

    test(
      'profile completion requires an active session before any profile write',
      () async {
        final Failure sessionFailure = UnauthenticatedFailure(
          rawError: StateError('signed out'),
          stackTrace: StackTrace.current,
        );
        final FakeSupabaseSessionRepository sessionRepository =
            FakeSupabaseSessionRepository()
              ..validSessionResult = Left(sessionFailure);
        final FakeUserProfileRepository profileRepository =
            FakeUserProfileRepository();
        final CompleteMyProfileUseCase useCase = CompleteMyProfileUseCase(
          userProfileRepositoryAbstraction: profileRepository,
          supabaseSessionRepositoryAbstraction: sessionRepository,
        );

        final Either<Failure, CompletedUserProfileEntity> result = await useCase
            .call(
              input: const ProfileSetupInputEntity(
                fullName: 'Test User',
                latitude: 30.1,
                longitude: 31.2,
                imagePath: null,
                imageMimeType: null,
              ),
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(sessionFailure),
        );
        expect(profileRepository.completeCalls, 0);
      },
    );
  });
}
