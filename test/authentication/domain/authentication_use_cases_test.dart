import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/get_access_token_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/get_authentication_startup_resolution_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/logout_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/refresh_remembered_session_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/resend_email_verification_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/reset_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_anonymously_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_up_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_email_otp_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_password_recovery_otp_use_case.dart';

void main() {
  late FakeAuthenticationRepository repository;
  late CancelToken cancelToken;
  late SessionEntity session;

  setUp(() {
    repository = FakeAuthenticationRepository();
    cancelToken = CancelToken();
    session = const SessionEntity(
      accessToken: 'access-token',
      tokenType: 'bearer',
      expiresIn: 3600,
      refreshToken: 'refresh-token',
      user: AuthenticationUserEntity(id: 'user-id'),
    );
  });

  test(
    'activate saved account forwards its session and authentication user',
    () async {
      final Either<Failure, AuthenticationUserEntity> expected = Right(
        session.user,
      );
      repository.result =
          Future<Either<Failure, AuthenticationUserEntity>>.value(expected);

      final Either<Failure, AuthenticationUserEntity> result =
          await ActivateSavedAccountUseCase(
            authenticationRepositoryAbstraction: repository,
          )(session: session);

      expect(result, same(expected));
      expectForwardedCall(repository, #activateSavedAccount, <Symbol, Object?>{
        #session: session,
      });
    },
  );

  test('get access token forwards the call and result', () async {
    final Either<Failure, String> expected = const Right('access-token');
    repository.result = Future<Either<Failure, String>>.value(expected);

    final Either<Failure, String> result = await GetAccessTokenUseCase(
      authenticationRepositoryAbstraction: repository,
    )();

    expect(result, same(expected));
    expectForwardedCall(repository, #getAccessToken, <Symbol, Object?>{});
  });

  test('startup resolution forwards the call and result', () async {
    const AuthenticationStartupResolutionEntity expectedValue =
        AuthenticationStartupResolutionEntity(
          destination: AuthenticationStartupDestination.register,
        );
    final Either<Failure, AuthenticationStartupResolutionEntity> expected =
        const Right(expectedValue);
    repository.result =
        Future<Either<Failure, AuthenticationStartupResolutionEntity>>.value(
          expected,
        );

    final Either<Failure, AuthenticationStartupResolutionEntity> result =
        await GetAuthenticationStartupResolutionUseCase(
          authenticationRepositoryAbstraction: repository,
        )(cancelToken: cancelToken);

    expect(result, same(expected));
    expectForwardedCall(
      repository,
      #getAuthenticationStartupResolution,
      <Symbol, Object?>{#cancelToken: cancelToken},
    );
  });

  test('logout forwards the cancellation token and result', () async {
    const SessionLogoutResultEntity logoutResult = SessionLogoutResultEntity(
      wasRememberMe: false,
    );
    final Either<Failure, SessionLogoutResultEntity> expected = const Right(
      logoutResult,
    );
    repository.result =
        Future<Either<Failure, SessionLogoutResultEntity>>.value(expected);

    final Either<Failure, SessionLogoutResultEntity> result =
        await LogoutUseCase(authenticationRepositoryAbstraction: repository)(
          cancelToken: cancelToken,
        );

    expect(result, same(expected));
    expectForwardedCall(repository, #logout, <Symbol, Object?>{
      #cancelToken: cancelToken,
    });
  });

  test(
    'current-session refresh forwards the cancellation token and result',
    () async {
      final Either<Failure, SessionEntity> expected = Right(session);
      repository.result = Future<Either<Failure, SessionEntity>>.value(
        expected,
      );

      final Either<Failure, SessionEntity> result =
          await RefreshCurrentSessionUseCase(
            authenticationRepositoryAbstraction: repository,
          )(cancelToken: cancelToken);

      expect(result, same(expected));
      expectForwardedCall(repository, #refreshCurrentSession, <Symbol, Object?>{
        #cancelToken: cancelToken,
      });
    },
  );

  test(
    'remembered-session refresh forwards the cancellation token and result',
    () async {
      final Either<Failure, SessionEntity> expected = Right(session);
      repository.result = Future<Either<Failure, SessionEntity>>.value(
        expected,
      );

      final Either<Failure, SessionEntity> result =
          await RefreshRememberedSessionUseCase(
            authenticationRepositoryAbstraction: repository,
          )(cancelToken: cancelToken);

      expect(result, same(expected));
      expectForwardedCall(
        repository,
        #refreshRememberedSession,
        <Symbol, Object?>{#cancelToken: cancelToken},
      );
    },
  );

  test('remove saved account forwards the call and result', () async {
    const RemoveSavedAccountResultEntity removed =
        RemoveSavedAccountResultEntity(savedAccountRemoved: true);
    final Either<Failure, RemoveSavedAccountResultEntity> expected =
        const Right(removed);
    repository.result =
        Future<Either<Failure, RemoveSavedAccountResultEntity>>.value(expected);

    final Either<Failure, RemoveSavedAccountResultEntity> result =
        await RemoveSavedAccountUseCase(
          authenticationRepositoryAbstraction: repository,
        )();

    expect(result, same(expected));
    expectForwardedCall(repository, #removeSavedAccount, <Symbol, Object?>{});
  });

  test(
    'resend verification forwards the email and cancellation token',
    () async {
      final Either<Failure, Unit> expected = const Right(unit);
      repository.result = Future<Either<Failure, Unit>>.value(expected);

      final Either<Failure, Unit> result = await ResendEmailVerificationUseCase(
        authenticationRepositoryAbstraction: repository,
      )(email: 'person@example.test', cancelToken: cancelToken);

      expect(result, same(expected));
      expectForwardedCall(
        repository,
        #resendEmailVerification,
        <Symbol, Object?>{
          #email: 'person@example.test',
          #cancelToken: cancelToken,
        },
      );
    },
  );

  test('password reset forwards the password, recovery token, and cancellation token', () async {
    const AuthenticationUserEntity user = AuthenticationUserEntity(
      id: 'user-id',
    );
    final Either<Failure, AuthenticationUserEntity> expected = const Right(
      user,
    );
    repository.result = Future<Either<Failure, AuthenticationUserEntity>>.value(
      expected,
    );

    final Either<Failure, AuthenticationUserEntity> result =
        await ResetPasswordUseCase(
          authenticationRepositoryAbstraction: repository,
        )(
          password: 'new-test-password',
          accessToken: 'recovery-access-token',
          cancelToken: cancelToken,
        );

    expect(result, same(expected));
    expectForwardedCall(repository, #resetPassword, <Symbol, Object?>{
      #password: 'new-test-password',
      #accessToken: 'recovery-access-token',
      #cancelToken: cancelToken,
    });
  });

  test('recovery email forwards the email and cancellation token', () async {
    final Either<Failure, Unit> expected = const Right(unit);
    repository.result = Future<Either<Failure, Unit>>.value(expected);

    final Either<Failure, Unit> result = await SendPasswordRecoveryEmailUseCase(
      authenticationRepositoryAbstraction: repository,
    )(email: 'person@example.test', cancelToken: cancelToken);

    expect(result, same(expected));
    expectForwardedCall(
      repository,
      #sendPasswordRecoveryEmail,
      <Symbol, Object?>{
        #email: 'person@example.test',
        #cancelToken: cancelToken,
      },
    );
  });

  test(
    'anonymous sign-in forwards the cancellation token and Unit result',
    () async {
      final Either<Failure, Unit> expected = const Right(unit);
      repository.result = Future<Either<Failure, Unit>>.value(expected);

      final Either<Failure, Unit> result = await SignInAnonymouslyUseCase(
        authenticationRepositoryAbstraction: repository,
      )(cancelToken: cancelToken);

      expect(result, same(expected));
      expectForwardedCall(repository, #signInAnonymously, <Symbol, Object?>{
        #cancelToken: cancelToken,
      });
    },
  );

  test(
    'email and password sign-in forwards credentials and authentication user',
    () async {
      final Either<Failure, AuthenticationUserEntity> expected = Right(
        session.user,
      );
      repository.result =
          Future<Either<Failure, AuthenticationUserEntity>>.value(expected);

      final Either<Failure, AuthenticationUserEntity> result =
          await SignInWithEmailAndPasswordUseCase(
            authenticationRepositoryAbstraction: repository,
          )(
            email: 'person@example.test',
            password: 'test-password',
            rememberMe: true,
            cancelToken: cancelToken,
          );

      expect(result, same(expected));
      expectForwardedCall(
        repository,
        #signInWithEmailAndPassword,
        <Symbol, Object?>{
          #email: 'person@example.test',
          #password: 'test-password',
          #rememberMe: true,
          #cancelToken: cancelToken,
        },
      );
    },
  );

  test(
    'email and password sign-up forwards credentials and registration attempt',
    () async {
      final Either<Failure, Unit> expected = const Right(unit);
      repository.result = Future<Either<Failure, Unit>>.value(expected);

      final Either<Failure, Unit> result =
          await SignUpWithEmailAndPasswordUseCase(
            authenticationRepositoryAbstraction: repository,
          )(
            email: 'person@example.test',
            password: 'test-password',
            registrationAttemptId: 'registration-attempt-1',
            cancelToken: cancelToken,
          );

      expect(result, same(expected));
      expectForwardedCall(
        repository,
        #signUpWithEmailAndPassword,
        <Symbol, Object?>{
          #email: 'person@example.test',
          #password: 'test-password',
          #registrationAttemptId: 'registration-attempt-1',
          #cancelToken: cancelToken,
        },
      );
    },
  );

  test(
    'email OTP verification forwards the email, code, and cancellation',
    () async {
      final Either<Failure, AuthenticationUserEntity> expected = Right(
        session.user,
      );
      repository.result =
          Future<Either<Failure, AuthenticationUserEntity>>.value(expected);

      final Either<Failure, AuthenticationUserEntity> result =
          await VerifyEmailOtpUseCase(
            authenticationRepositoryAbstraction: repository,
          )(
            email: 'person@example.test',
            token: '123456',
            cancelToken: cancelToken,
          );

      expect(result, same(expected));
      expectForwardedCall(repository, #verifyEmailOtp, <Symbol, Object?>{
        #email: 'person@example.test',
        #token: '123456',
        #cancelToken: cancelToken,
      });
    },
  );

  test(
    'recovery OTP verification forwards the email, code, and cancellation',
    () async {
      final Either<Failure, SessionEntity> expected = Right(session);
      repository.result = Future<Either<Failure, SessionEntity>>.value(
        expected,
      );

      final Either<Failure, SessionEntity> result =
          await VerifyPasswordRecoveryOtpUseCase(
            authenticationRepositoryAbstraction: repository,
          )(
            email: 'person@example.test',
            token: '654321',
            cancelToken: cancelToken,
          );

      expect(result, same(expected));
      expectForwardedCall(
        repository,
        #verifyPasswordRecoveryOtp,
        <Symbol, Object?>{
          #email: 'person@example.test',
          #token: '654321',
          #cancelToken: cancelToken,
        },
      );
    },
  );

  test('use cases return repository failures unchanged', () async {
    const Failure failure = UnknownFailure(
      message: 'temporary data failure',
      code: 'test_failure',
    );
    final Either<Failure, String> expected = Left(failure);
    repository.result = Future<Either<Failure, String>>.value(expected);

    final Either<Failure, String> result = await GetAccessTokenUseCase(
      authenticationRepositoryAbstraction: repository,
    )();

    expect(result, same(expected));
    expect(
      result.swap().getOrElse(() => throw StateError('Expected failure')),
      same(failure),
    );
  });
}

void expectForwardedCall(
  FakeAuthenticationRepository repository,
  Symbol method,
  Map<Symbol, Object?> expectedArguments,
) {
  expect(repository.invocations, hasLength(1));
  expect(repository.invocations.single.memberName, method);
  expect(repository.invocations.single.namedArguments, expectedArguments);
}

class FakeAuthenticationRepository
    implements AuthenticationRepositoryAbstraction {
  final List<Invocation> invocations = <Invocation>[];
  Object? result;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    invocations.add(invocation);
    return result;
  }
}
