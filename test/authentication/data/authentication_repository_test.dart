import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_transport_failures.dart';
import 'package:shopping/user/modules/authentication/data/repository_implementation/authentication_repository_implementation.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_logout_result_entity.dart';

import 'authentication_test_fakes.dart';

void main() {
  late FakeAuthenticationLocalDataSource localDataSource;
  late FakeAuthenticationRemoteDataSource remoteDataSource;
  late AuthenticationRepositoryImplementation repository;
  late List<String> events;

  setUp(() {
    events = <String>[];
    localDataSource = FakeAuthenticationLocalDataSource(events: events);
    remoteDataSource = FakeAuthenticationRemoteDataSource(events: events);
    repository = AuthenticationRepositoryImplementation(
      localDataSourceAbstraction: localDataSource,
      remoteDataSourceAbstraction: remoteDataSource,
    );
  });

  group('startup resolution', () {
    test(
      'onboarding takes precedence and short-circuits other local reads',
      () async {
        localDataSource.onboardingComplete = false;

        final result = await repository.getAuthenticationStartupResolution(
          cancelToken: CancelToken(),
        );

        expect(
          result
              .getOrElse(() => throw StateError('Expected startup resolution'))
              .destination,
          AuthenticationStartupDestination.onboarding,
        );
        expect(localDataSource.calls, <String>['getOnboardingComplete']);
      },
    );

    test('an authenticated local session refreshes its stored token and carries its user home', () async {
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'active-refresh';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'active-refresh';

      final Either<Failure, AuthenticationStartupResolutionEntity> result =
          await repository.getAuthenticationStartupResolution(
            cancelToken: CancelToken(),
          );
      final AuthenticationStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(resolution.destination, AuthenticationStartupDestination.home);
      expect(resolution.authenticationUserEntity?.id, 'test-user-id');
      expect(localDataSource.calls, contains('getActiveRefreshToken'));
      expect(remoteDataSource.calls.single.method, 'refreshSession');
      expect(localDataSource.accessToken, 'test-access-token');
      expect(localDataSource.activeRefreshToken, 'test-refresh-token');
      expect(localDataSource.rememberedRefreshToken, 'test-refresh-token');
      expect(
        localDataSource.calls,
        isNot(contains('getAccessTokenPreference')),
      );
      expect(localDataSource.calls, isNot(contains('getRememberMePreference')));
    });

    test(
      'a temporary refresh failure keeps the active session for retry',
      () async {
        final Failure failure = authenticationTestFailure(
          'refresh service is temporarily unavailable',
        );
        localDataSource.loggedIn = true;
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'active-refresh';
        remoteDataSource.responseResults['refreshSession'] = Left(failure);

        final Either<Failure, AuthenticationStartupResolutionEntity> result =
            await repository.getAuthenticationStartupResolution(
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected refresh failure'),
          ),
          same(failure),
        );
        expect(localDataSource.accessToken, 'active-access');
        expect(localDataSource.activeRefreshToken, 'active-refresh');
        expect(localDataSource.loggedIn, isTrue);
      },
    );

    test(
      'an expired active session falls back to a different remembered account',
      () async {
        final RefreshTokenInvalidFailure failure = RefreshTokenInvalidFailure(
          message: 'The current session expired',
          code: 'refresh_token_not_found',
          rawError: StateError('Refresh token expired'),
          stackTrace: StackTrace.current,
        );
        localDataSource.loggedIn = true;
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'expired-active-refresh';
        localDataSource.rememberMe = true;
        localDataSource.rememberedRefreshToken = 'different-saved-refresh';
        remoteDataSource.responseResults['refreshSession'] = Left(failure);

        final Either<Failure, AuthenticationStartupResolutionEntity> result =
            await repository.getAuthenticationStartupResolution(
              cancelToken: CancelToken(),
            );
        final AuthenticationStartupResolutionEntity resolution = result
            .getOrElse(() => throw StateError('Expected startup resolution'));

        expect(
          resolution.destination,
          AuthenticationStartupDestination.rememberedAccount,
        );
        expect(resolution.warning, same(failure));
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.loggedIn, isFalse);
        expect(
          localDataSource.rememberedRefreshToken,
          'different-saved-refresh',
        );
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test('an expired remembered session falls back to register without a home user', () async {
      final RefreshTokenInvalidFailure failure = RefreshTokenInvalidFailure(
        message: 'The remembered session expired',
        code: 'refresh_token_not_found',
        rawError: StateError('Refresh token expired'),
        stackTrace: StackTrace.current,
      );
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'remembered-refresh';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'remembered-refresh';
      remoteDataSource.responseResults['refreshSession'] = Left(failure);

      final Either<Failure, AuthenticationStartupResolutionEntity> result =
          await repository.getAuthenticationStartupResolution(
            cancelToken: CancelToken(),
          );
      final AuthenticationStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(resolution.destination, AuthenticationStartupDestination.register);
      expect(resolution.authenticationUserEntity, isNull);
      expect(resolution.warning, isA<RememberedAccountSessionRemovedFailure>());
      expect(
        (resolution.warning as RememberedAccountSessionRemovedFailure).rawError,
        same(failure),
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
      expect(localDataSource.loggedIn, isFalse);
    });

    test('logged-out startup clears a temporary active session but preserves Remember Me', () async {
      localDataSource.loggedIn = false;
      localDataSource.accessToken = 'temporary-access';
      localDataSource.activeRefreshToken = 'temporary-refresh';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final result = await repository.getAuthenticationStartupResolution(
        cancelToken: CancelToken(),
      );

      expect(
        result
            .getOrElse(() => throw StateError('Expected startup resolution'))
            .destination,
        AuthenticationStartupDestination.rememberedAccount,
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
      expect(localDataSource.rememberMe, isTrue);
    });

    test(
      'logged-out startup without a saved account routes to register',
      () async {
        localDataSource.loggedIn = false;

        final result = await repository.getAuthenticationStartupResolution(
          cancelToken: CancelToken(),
        );

        expect(
          result
              .getOrElse(() => throw StateError('Expected startup resolution'))
              .destination,
          AuthenticationStartupDestination.register,
        );
        expect(localDataSource.calls, contains('logout'));
      },
    );

    test('startup surfaces incomplete active-session cleanup', () async {
      final Failure failure = authenticationTestFailure(
        'active refresh token could not be removed',
      );
      localDataSource.failures['removeActiveRefreshToken'] = failure;
      localDataSource.accessToken = 'temporary-access';
      localDataSource.activeRefreshToken = 'temporary-refresh';

      final Either<Failure, AuthenticationStartupResolutionEntity> result =
          await repository.getAuthenticationStartupResolution(
            cancelToken: CancelToken(),
          );
      final AuthenticationStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(resolution.destination, AuthenticationStartupDestination.register);
      expect(resolution.warning, same(failure));
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, 'temporary-refresh');
      expect(localDataSource.loggedIn, isFalse);
    });

    test('logged-in preference with a missing token clears the broken session and falls back', () async {
      localDataSource.loggedIn = true;
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final result = await repository.getAuthenticationStartupResolution(
        cancelToken: CancelToken(),
      );
      final AuthenticationStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(
        resolution.destination,
        AuthenticationStartupDestination.rememberedAccount,
      );
      expect(resolution.warning, isA<CacheKeyNotFoundFailure>());
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
    });

    test('logged-in startup rejects a missing active refresh token', () async {
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final Either<Failure, AuthenticationStartupResolutionEntity> result =
          await repository.getAuthenticationStartupResolution(
            cancelToken: CancelToken(),
          );
      final AuthenticationStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(
        resolution.destination,
        AuthenticationStartupDestination.rememberedAccount,
      );
      expect(resolution.warning, isA<CacheKeyNotFoundFailure>());
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
    });

    test('preference failures are surfaced as warnings without losing the fallback route', () async {
      final Failure failure = authenticationTestFailure(
        'onboarding read failed',
      );
      localDataSource.failures['getOnboardingComplete'] = failure;

      final result = await repository.getAuthenticationStartupResolution(
        cancelToken: CancelToken(),
      );
      final AuthenticationStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(
        resolution.destination,
        AuthenticationStartupDestination.onboarding,
      );
      expect(resolution.warning, same(failure));
    });
  });

  group('email and password registration', () {
    test('cancelled account creation does not make a remote request', () async {
      final CancelToken cancelToken = CancelToken()..cancel('cancelled');

      final Either<Failure, Unit> result = await repository
          .signUpWithEmailAndPassword(
            email: 'new@example.test',
            password: 'test-password',
            registrationAttemptId: 'registration-attempt-1',
            cancelToken: cancelToken,
          );

      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected cancellation'),
        ),
        isA<CancelledRequestFailure>(),
      );
      expect(remoteDataSource.calls, isEmpty);
      expect(localDataSource.calls, isEmpty);
    });

    test('signup validates a new user and does not create a session', () async {
      remoteDataSource.responseResults['createAccount'] = Right(
        remoteDataSource.response(<String, dynamic>{
          'user': remoteDataSource.userJson(userId: 'created-user'),
          'session': null,
        }),
      );

      final Either<Failure, Unit> result = await repository
          .signUpWithEmailAndPassword(
            email: 'new@example.test',
            password: 'test-password',
            registrationAttemptId: 'registration-attempt-1',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(localDataSource.calls, isEmpty);
    });

    test('does not infer account existence from empty identities', () async {
      remoteDataSource.responseResults['createAccount'] = Right(
        remoteDataSource.response(<String, dynamic>{
          'user': <String, dynamic>{
            ...remoteDataSource.userJson(userId: 'existing-user'),
            'identities': <dynamic>[],
          },
          'session': null,
        }),
      );

      final Either<Failure, Unit> result = await repository
          .signUpWithEmailAndPassword(
            email: 'used@example.test',
            password: 'new-password-is-not-applied',
            registrationAttemptId: 'registration-attempt-2',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(localDataSource.calls, isEmpty);
    });

    test(
      'sign-up failures are propagated without email-existence inference',
      () async {
        final Failure expectedFailure = UnknownFailure(
          code: 'email_exists',
          message: 'The provider returned an opaque sign-up failure',
        );
        remoteDataSource.responseResults['createAccount'] = Left(
          expectedFailure,
        );

        final Either<Failure, Unit> result = await repository
            .signUpWithEmailAndPassword(
              email: 'used@example.test',
              password: 'test-password',
              registrationAttemptId: 'registration-attempt-3',
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected sign-up failure'),
          ),
          same(expectedFailure),
        );
      },
    );

    test(
      'signup rejects malformed success responses as InvalidResponseFailure',
      () async {
        remoteDataSource.responseResults['createAccount'] = Right(
          remoteDataSource.response(<String, dynamic>{
            'user': <String, dynamic>{},
          }),
        );

        final result = await repository.signUpWithEmailAndPassword(
          email: 'new@example.test',
          password: 'test-password',
          registrationAttemptId: 'registration-attempt-4',
          cancelToken: CancelToken(),
        );

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected malformed response failure'),
          ),
          isA<InvalidResponseFailure>(),
        );
      },
    );

    test('successful login saves the current session and replaces Remember Me when selected', () async {
      localDataSource.rememberMe = false;
      localDataSource.rememberedRefreshToken = 'old-saved-refresh';
      remoteDataSource.responseResults['login'] = Right(
        remoteDataSource.response(
          remoteDataSource.sessionJson(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          ),
        ),
      );

      final result = await repository.signInWithEmailAndPassword(
        email: 'person@example.test',
        password: 'test-password',
        rememberMe: true,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(
        result
            .getOrElse(() => throw StateError('Expected authenticated user'))
            .id,
        'test-user-id',
      );
      expect(localDataSource.accessToken, 'new-access');
      expect(localDataSource.activeRefreshToken, 'new-refresh');
      expect(localDataSource.rememberedRefreshToken, 'new-refresh');
      expect(localDataSource.rememberMe, isTrue);
      expect(localDataSource.loggedIn, isTrue);
      expect(events, <String>[
        'remote.login',
        'local.saveAccessTokenPreference',
        'local.saveActiveRefreshToken',
        'local.saveRememberedRefreshToken',
        'local.saveRememberMePreference',
        'local.saveLoggedInPreference',
      ]);
    });

    test('login without Remember Me leaves the saved token and preference untouched', () async {
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-account-refresh';

      final result = await repository.signInWithEmailAndPassword(
        email: 'other@example.test',
        password: 'test-password',
        rememberMe: false,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(localDataSource.accessToken, 'test-access-token');
      expect(localDataSource.activeRefreshToken, 'test-refresh-token');
      expect(localDataSource.rememberedRefreshToken, 'saved-account-refresh');
      expect(localDataSource.rememberMe, isTrue);
      expect(
        localDataSource.calls,
        isNot(contains('saveRememberedRefreshToken')),
      );
      expect(
        localDataSource.calls,
        isNot(contains('saveRememberMePreference')),
      );
    });

    test(
      'failed Remember Me marker write removes the incomplete saved token',
      () async {
        final Failure failure = authenticationTestFailure(
          'Remember Me preference write failed',
        );
        localDataSource.failures['saveRememberMePreference'] = failure;

        final Either<Failure, AuthenticationUserEntity> result =
            await repository.signInWithEmailAndPassword(
              email: 'person@example.test',
              password: 'test-password',
              rememberMe: true,
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(failure),
        );
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.rememberedRefreshToken, isNull);
        expect(localDataSource.rememberMe, isFalse);
        expect(localDataSource.loggedIn, isFalse);
      },
    );

    test('login converts an unverified email response to the dedicated auth failure', () async {
      remoteDataSource.responseResults['login'] = Left(
        UnknownFailure(
          code: 'email_not_confirmed',
          message: 'Email not confirmed',
        ),
      );

      final result = await repository.signInWithEmailAndPassword(
        email: 'person@example.test',
        password: 'test-password',
        rememberMe: false,
        cancelToken: CancelToken(),
      );

      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected login failure'),
        ),
        isA<EmailNotVerifiedFailure>(),
      );
      expect(localDataSource.calls, isEmpty);
    });

    test('cancelled login is rejected before the remote call', () async {
      final CancelToken cancelToken = CancelToken()..cancel('cancelled');

      final result = await repository.signInWithEmailAndPassword(
        email: 'person@example.test',
        password: 'test-password',
        rememberMe: false,
        cancelToken: cancelToken,
      );

      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected cancellation'),
        ),
        isA<CancelledRequestFailure>(),
      );
      expect(remoteDataSource.calls, isEmpty);
      expect(localDataSource.calls, isEmpty);
    });
  });

  group('anonymous session', () {
    test('stores only active anonymous tokens and leaves login and Remember Me preferences alone', () async {
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-account-refresh';

      final result = await repository.signInAnonymously(
        cancelToken: CancelToken(),
      );
      expect(result, const Right(unit));
      expect(localDataSource.accessToken, 'test-access-token');
      expect(localDataSource.activeRefreshToken, 'test-refresh-token');
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberMe, isTrue);
      expect(localDataSource.rememberedRefreshToken, 'saved-account-refresh');
      expect(localDataSource.calls, <String>[
        'saveAccessTokenPreference',
        'saveActiveRefreshToken',
      ]);
    });

    test(
      'cancellation before guest signup prevents both remote and local work',
      () async {
        final CancelToken cancelToken = CancelToken()..cancel('cancelled');

        final result = await repository.signInAnonymously(
          cancelToken: cancelToken,
        );

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected cancellation'),
          ),
          isA<CancelledRequestFailure>(),
        );
        expect(remoteDataSource.calls, isEmpty);
        expect(localDataSource.calls, isEmpty);
      },
    );
  });

  group('email verification and recovery', () {
    test('signup OTP verifies with signup type and creates the remembered session if none exists', () async {
      final Either<Failure, AuthenticationUserEntity> result = await repository
          .verifyEmailOtp(
            email: 'person@example.test',
            token: '123456',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw StateError('Expected verified user')).id,
        'test-user-id',
      );
      expect(remoteDataSource.calls.single.method, 'verifyOtp');
      expect(remoteDataSource.calls.single.arguments['type'], 'signup');
      expect(localDataSource.accessToken, 'test-access-token');
      expect(localDataSource.activeRefreshToken, 'test-refresh-token');
      expect(localDataSource.rememberedRefreshToken, 'test-refresh-token');
      expect(localDataSource.rememberMe, isTrue);
      expect(localDataSource.loggedIn, isTrue);
    });

    test('signup OTP preserves an existing remembered account', () async {
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'existing-saved-refresh';

      await repository.verifyEmailOtp(
        email: 'new@example.test',
        token: '123456',
        cancelToken: CancelToken(),
      );

      expect(localDataSource.rememberedRefreshToken, 'existing-saved-refresh');
      expect(localDataSource.rememberMe, isTrue);
      expect(localDataSource.loggedIn, isTrue);
    });

    test('failed signup OTP Remember Me marker write removes the incomplete saved token', () async {
      final Failure failure = authenticationTestFailure(
        'Remember Me preference write failed',
      );
      localDataSource.failures['saveRememberMePreference'] = failure;

      final Either<Failure, AuthenticationUserEntity> result = await repository
          .verifyEmailOtp(
            email: 'person@example.test',
            token: '123456',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(failure),
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
      expect(localDataSource.loggedIn, isFalse);
    });

    test(
      'resend confirmation and recovery email are remote-only operations',
      () async {
        final Either<Failure, Unit> resendResult = await repository
            .resendEmailVerification(
              email: 'person@example.test',
              cancelToken: CancelToken(),
            );
        final Either<Failure, Unit> recoveryResult = await repository
            .sendPasswordRecoveryEmail(
              email: 'person@example.test',
              cancelToken: CancelToken(),
            );

        expect(resendResult.isRight(), isTrue);
        expect(recoveryResult.isRight(), isTrue);
        expect(remoteDataSource.calls.map((call) => call.method), <String>[
          'resendSignupConfirmation',
          'requestPasswordRecovery',
        ]);
        expect(localDataSource.calls, isEmpty);
      },
    );

    test('recovery OTP creates a temporary active session without logging in or replacing saved account', () async {
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-account-refresh';

      final result = await repository.verifyPasswordRecoveryOtp(
        email: 'person@example.test',
        token: '654321',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(remoteDataSource.calls.single.arguments['type'], 'recovery');
      expect(localDataSource.accessToken, 'test-access-token');
      expect(localDataSource.activeRefreshToken, 'test-refresh-token');
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberMe, isTrue);
      expect(localDataSource.rememberedRefreshToken, 'saved-account-refresh');
    });

    test('reset password clears the temporary active tokens and preserves Remember Me', () async {
      localDataSource.accessToken = 'recovery-access';
      localDataSource.activeRefreshToken = 'recovery-refresh';
      localDataSource.loggedIn = false;
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final result = await repository.resetPassword(
        password: 'new-test-password',
        accessToken: 'recovery-access',
        cancelToken: CancelToken(),
      );

      expect(
        result.getOrElse(() => throw StateError('Expected user')).id,
        'test-user-id',
      );
      expect(
        remoteDataSource.calls.single.arguments['accessToken'],
        'recovery-access',
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
      expect(localDataSource.rememberMe, isTrue);
    });

    test('reset password reports malformed success after clearing the temporary session', () async {
      remoteDataSource.responseResults['resetPassword'] = Right(
        remoteDataSource.response(<String, dynamic>{'id': ''}),
      );
      localDataSource.accessToken = 'recovery-access';
      localDataSource.activeRefreshToken = 'recovery-refresh';

      final result = await repository.resetPassword(
        password: 'new-test-password',
        accessToken: 'recovery-access',
        cancelToken: CancelToken(),
      );

      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected parse failure'),
        ),
        isA<InvalidResponseFailure>(),
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
    });
  });

  group('access token and refresh flows', () {
    test(
      'getAccessToken trims a stored value and rejects empty or missing values',
      () async {
        localDataSource.accessToken = '  access-token  ';
        final Either<Failure, String> storedResult = await repository
            .getAccessToken();

        expect(storedResult, const Right('access-token'));

        localDataSource.accessToken = '  ';
        final Either<Failure, String> emptyResult = await repository
            .getAccessToken();
        expect(
          emptyResult.swap().getOrElse(
            () => throw StateError('Expected corruption'),
          ),
          isA<CacheCorruptedFailure>(),
        );

        localDataSource.accessToken = null;
        final Either<Failure, String> missingResult = await repository
            .getAccessToken();
        expect(
          missingResult.swap().getOrElse(
            () => throw StateError('Expected missing token'),
          ),
          isA<CacheKeyNotFoundFailure>(),
        );
      },
    );

    test('current-session refresh rotates active tokens', () async {
      localDataSource.activeRefreshToken = 'old-active-refresh';
      localDataSource.rememberedRefreshToken = 'different-saved-refresh';
      remoteDataSource.responseResults['refreshSession'] = Right(
        remoteDataSource.response(
          remoteDataSource.sessionJson(
            accessToken: 'new-active-access',
            refreshToken: 'new-active-refresh',
          ),
        ),
      );

      final result = await repository.refreshCurrentSession(
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(localDataSource.accessToken, 'new-active-access');
      expect(localDataSource.activeRefreshToken, 'new-active-refresh');
      expect(localDataSource.rememberedRefreshToken, 'different-saved-refresh');
    });

    test(
      'current-session refresh keeps an identical saved session token rotated',
      () async {
        localDataSource.activeRefreshToken = 'same-refresh';
        localDataSource.rememberedRefreshToken = 'same-refresh';
        remoteDataSource.responseResults['refreshSession'] = Right(
          remoteDataSource.response(
            remoteDataSource.sessionJson(
              accessToken: 'new-access',
              refreshToken: 'new-refresh',
            ),
          ),
        );

        await repository.refreshCurrentSession(cancelToken: CancelToken());

        expect(localDataSource.activeRefreshToken, 'new-refresh');
        expect(localDataSource.rememberedRefreshToken, 'new-refresh');
      },
    );

    test('invalid active refresh clears a matching saved session', () async {
      remoteDataSource.responseResults['refreshSession'] = Left(
        const RefreshTokenInvalidFailure(
          rawError: 'refresh_token_not_found',
          stackTrace: null,
        ),
      );
      localDataSource.activeRefreshToken = 'same-refresh';
      localDataSource.rememberedRefreshToken = 'same-refresh';
      localDataSource.rememberMe = true;

      final Either<Failure, SessionEntity> result = await repository
          .refreshCurrentSession(cancelToken: CancelToken());

      expect(result.isLeft(), isTrue);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
    });

    test(
      'invalid active refresh preserves a different saved account',
      () async {
        remoteDataSource.responseResults['refreshSession'] = Left(
          const RefreshTokenInvalidFailure(
            rawError: 'refresh_token_not_found',
            stackTrace: null,
          ),
        );
        localDataSource.activeRefreshToken = 'active-refresh';
        localDataSource.rememberedRefreshToken = 'different-saved-refresh';
        localDataSource.rememberMe = true;

        final Either<Failure, SessionEntity> result = await repository
            .refreshCurrentSession(cancelToken: CancelToken());

        expect(result.isLeft(), isTrue);
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(
          localDataSource.rememberedRefreshToken,
          'different-saved-refresh',
        );
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test(
      'malformed current refresh clears the matching saved account',
      () async {
        localDataSource.activeRefreshToken = 'same-refresh';
        localDataSource.rememberedRefreshToken = 'same-refresh';
        localDataSource.rememberMe = true;
        remoteDataSource.responseResults['refreshSession'] = Right(
          remoteDataSource.response(<String, dynamic>{
            'access_token': 'partial',
          }),
        );

        final Either<Failure, SessionEntity> result = await repository
            .refreshCurrentSession(cancelToken: CancelToken());

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected invalid response'),
          ),
          isA<InvalidResponseFailure>(),
        );
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.rememberedRefreshToken, isNull);
        expect(localDataSource.rememberMe, isFalse);
      },
    );

    test(
      'transient current-refresh errors preserve active and remembered tokens',
      () async {
        final Failure failure = authenticationTestFailure(
          'network unavailable',
        );
        remoteDataSource.responseResults['refreshSession'] = Left(failure);
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'active-refresh';
        localDataSource.rememberedRefreshToken = 'saved-refresh';

        final result = await repository.refreshCurrentSession(
          cancelToken: CancelToken(),
        );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(failure),
        );
        expect(localDataSource.accessToken, 'active-access');
        expect(localDataSource.activeRefreshToken, 'active-refresh');
        expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
      },
    );

    test(
      'remembered-session refresh rotates only the saved refresh token',
      () async {
        localDataSource.rememberedRefreshToken = 'old-saved-refresh';
        localDataSource.accessToken = 'other-active-access';
        localDataSource.activeRefreshToken = 'other-active-refresh';
        remoteDataSource.responseResults['refreshSession'] = Right(
          remoteDataSource.response(
            remoteDataSource.sessionJson(
              accessToken: 'remembered-access',
              refreshToken: 'new-saved-refresh',
              userId: 'saved-user',
            ),
          ),
        );

        final result = await repository.refreshRememberedSession(
          cancelToken: CancelToken(),
        );
        final SessionEntity session = result.getOrElse(
          () => throw StateError('Expected refreshed remembered session'),
        );

        expect(session.accessToken, 'remembered-access');
        expect(session.user.id, 'saved-user');
        expect(localDataSource.rememberedRefreshToken, 'new-saved-refresh');
        expect(localDataSource.accessToken, 'other-active-access');
        expect(localDataSource.activeRefreshToken, 'other-active-refresh');
        expect(localDataSource.loggedIn, isFalse);
      },
    );

    test(
      'expired remembered refresh removes its saved token and marker',
      () async {
        localDataSource.rememberedRefreshToken = 'expired-refresh';
        localDataSource.rememberMe = true;
        remoteDataSource.responseResults['refreshSession'] = Left(
          const RefreshTokenInvalidFailure(
            rawError: 'refresh_token_not_found',
            stackTrace: null,
          ),
        );

        final result = await repository.refreshRememberedSession(
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(localDataSource.rememberedRefreshToken, isNull);
        expect(localDataSource.rememberMe, isFalse);
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
      },
    );

    test(
      'transient remembered refresh errors preserve the saved account',
      () async {
        final Failure failure = authenticationTestFailure(
          'network unavailable',
        );
        localDataSource.rememberedRefreshToken = 'saved-refresh';
        localDataSource.rememberMe = true;
        remoteDataSource.responseResults['refreshSession'] = Left(failure);

        final Either<Failure, SessionEntity> result = await repository
            .refreshRememberedSession(cancelToken: CancelToken());

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected refresh failure'),
          ),
          same(failure),
        );
        expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test('malformed remembered refresh clears the saved account', () async {
      localDataSource.rememberedRefreshToken = 'saved-refresh';
      localDataSource.rememberMe = true;
      remoteDataSource.responseResults['refreshSession'] = Right(
        remoteDataSource.response(<String, dynamic>{'access_token': 'partial'}),
      );

      final Either<Failure, SessionEntity> result = await repository
          .refreshRememberedSession(cancelToken: CancelToken());

      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected invalid response'),
        ),
        isA<InvalidResponseFailure>(),
      );
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
    });
  });

  group('saved account lifecycle', () {
    test(
      'activateSavedAccount installs the session and marks the app logged in',
      () async {
        localDataSource.rememberMe = true;
        localDataSource.rememberedRefreshToken = 'remembered-refresh';
        final SessionEntity session = SessionEntity(
          accessToken: 'remembered-access',
          tokenType: 'bearer',
          expiresIn: 3600,
          refreshToken: 'remembered-refresh',
          user: const AuthenticationUserEntity(id: 'saved-user'),
        );

        final result = await repository.activateSavedAccount(session: session);

        expect(result.isRight(), isTrue);
        expect(
          result
              .getOrElse(() => throw StateError('Expected activated user'))
              .id,
          'saved-user',
        );
        expect(localDataSource.accessToken, 'remembered-access');
        expect(localDataSource.activeRefreshToken, 'remembered-refresh');
        expect(localDataSource.loggedIn, isTrue);
        expect(localDataSource.rememberedRefreshToken, 'remembered-refresh');
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test(
      'activateSavedAccount rejects an empty token without touching storage',
      () async {
        const SessionEntity session = SessionEntity(
          accessToken: ' ',
          tokenType: 'bearer',
          expiresIn: 3600,
          refreshToken: 'refresh-token',
          user: AuthenticationUserEntity(id: 'user-id'),
        );

        final Either<Failure, AuthenticationUserEntity> result =
            await repository.activateSavedAccount(session: session);

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected invalid session'),
          ),
          isA<CacheCorruptedFailure>(),
        );
        expect(localDataSource.calls, isEmpty);
        expect(localDataSource.loggedIn, isFalse);
      },
    );

    test('removeSavedAccount removes both saved values before cleaning active state', () async {
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'active-refresh';
      localDataSource.loggedIn = true;

      final result = await repository.removeSavedAccount();

      final savedResult = result.getOrElse(
        () => throw StateError('Expected remove-saved-account result'),
      );
      expect(savedResult.savedAccountRemoved, isTrue);
      expect(savedResult.sessionCleanupFailure, isNull);
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(
        events.indexOf('local.removeRememberMePreference'),
        lessThan(events.indexOf('local.logout')),
      );
    });

    test('removeSavedAccount reports the first removal failure and still attempts both deletions', () async {
      final Failure failure = authenticationTestFailure(
        'saved token deletion failed',
      );
      localDataSource.failures['removeRememberedRefreshToken'] = failure;
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final result = await repository.removeSavedAccount();
      final savedResult = result.getOrElse(
        () => throw StateError('Expected remove-saved-account result'),
      );

      expect(savedResult.savedAccountRemoved, isFalse);
      expect(savedResult.savedAccountRemovalFailure, same(failure));
      expect(localDataSource.calls, contains('removeRememberMePreference'));
      expect(localDataSource.calls, isNot(contains('logout')));
    });
  });

  group('logout lifecycle', () {
    test('revokes remotely when no remembered account exists, then clears local session', () async {
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'active-refresh';
      localDataSource.rememberMe = false;

      final result = await repository.logout(cancelToken: CancelToken());
      final logoutResult = result.getOrElse(
        () => throw StateError('Expected logout result'),
      );

      expect(remoteDataSource.calls.single.method, 'logout');
      expect(logoutResult.wasRememberMe, isFalse);
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(
        events.indexOf('remote.logout'),
        lessThan(events.indexOf('local.logout')),
      );
    });

    test('attempts remote revocation without a saved account even if the active refresh token is missing', () async {
      localDataSource.rememberMe = false;
      localDataSource.accessToken = 'active-access';

      final Either<Failure, SessionLogoutResultEntity> result = await repository
          .logout(cancelToken: CancelToken());

      expect(result.isRight(), isTrue);
      expect(remoteDataSource.calls.single.method, 'logout');
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
    });

    test('attempts remote revocation with a blank active refresh token and no saved account', () async {
      localDataSource.rememberMe = false;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = '  ';

      final Either<Failure, SessionLogoutResultEntity> result = await repository
          .logout(cancelToken: CancelToken());

      expect(result.isRight(), isTrue);
      expect(remoteDataSource.calls.single.method, 'logout');
      expect(localDataSource.accessToken, isNull);
    });

    test('preserves a saved account when no active refresh token can identify the current account', () async {
      localDataSource.rememberMe = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final Either<Failure, SessionLogoutResultEntity> result = await repository
          .logout(cancelToken: CancelToken());

      expect(result.isRight(), isTrue);
      expect(remoteDataSource.calls, isEmpty);
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
      expect(localDataSource.rememberMe, isTrue);
    });

    test('preserves a matching remembered refresh token by skipping remote revocation', () async {
      localDataSource.loggedIn = true;
      localDataSource.rememberMe = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'same-refresh';
      localDataSource.rememberedRefreshToken = 'same-refresh';

      final result = await repository.logout(cancelToken: CancelToken());
      final logoutResult = result.getOrElse(
        () => throw StateError('Expected logout result'),
      );

      expect(logoutResult.wasRememberMe, isTrue);
      expect(remoteDataSource.calls, isEmpty);
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.rememberedRefreshToken, 'same-refresh');
      expect(localDataSource.rememberMe, isTrue);
    });

    test(
      'revokes a different active session while preserving the saved account',
      () async {
        localDataSource.loggedIn = true;
        localDataSource.rememberMe = true;
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'active-account-refresh';
        localDataSource.rememberedRefreshToken = 'saved-account-refresh';

        final result = await repository.logout(cancelToken: CancelToken());

        expect(result.isRight(), isTrue);
        expect(remoteDataSource.calls.single.method, 'logout');
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.rememberedRefreshToken, 'saved-account-refresh');
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test(
      'does not revoke remotely when the active refresh token cannot be read',
      () async {
        final Failure failure = authenticationTestFailure(
          'active refresh-token read failed',
        );
        localDataSource.failures['getActiveRefreshToken'] = failure;
        localDataSource.rememberMe = true;
        localDataSource.rememberedRefreshToken = 'saved-refresh';

        final Either<Failure, SessionLogoutResultEntity> result =
            await repository.logout(cancelToken: CancelToken());

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected read failure'),
          ),
          same(failure),
        );
        expect(remoteDataSource.calls, isEmpty);
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test('local session is still cleared when remote logout fails and the failure is returned', () async {
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'active-refresh';
      final Failure failure = authenticationTestFailure('remote logout failed');
      remoteDataSource.unitResults['logout'] = Left(failure);

      final result = await repository.logout(cancelToken: CancelToken());

      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected remote failure'),
        ),
        same(failure),
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
    });

    test(
      'reports failed local cleanup after remote revocation also fails',
      () async {
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'active-refresh';
        final Failure remoteFailure = authenticationTestFailure(
          'remote logout failed',
        );
        final Failure localFailure = authenticationTestFailure(
          'access token removal failed',
        );
        remoteDataSource.unitResults['logout'] = Left(remoteFailure);
        localDataSource.failures['removeAccessTokenPreference'] = localFailure;

        final Either<Failure, SessionLogoutResultEntity> result =
            await repository.logout(cancelToken: CancelToken());
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected combined cleanup failure'),
        );

        expect(failure, isA<CacheWriteFailure>());
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.accessToken, 'active-access');
        expect(localDataSource.loggedIn, isFalse);
      },
    );
  });
}
