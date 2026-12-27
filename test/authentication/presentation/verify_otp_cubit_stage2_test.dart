import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/resend_email_verification_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_email_otp_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_password_recovery_otp_use_case.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_cubit.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_states.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/screen/verify_otp_screen.dart';

import 'authentication_presentation_test_support.dart';

void main() {
  test(
    'accepts only six numeric digits and retains network failures for retry',
    () async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final VerifyOtpCubit cubit = createVerifyOtpCubit(
        repository,
        flow: VerifyOtpFlow.signUp,
      );
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      cubit.onCodeChanged('12345');
      expect(cubit.state.activeContinueButton, isFalse);
      expect(cubit.enteredCode, isNull);
      cubit.onCodeComplete('12a456');
      expect(cubit.state.activeContinueButton, isFalse);
      cubit.onCodeComplete('123456');
      expect(cubit.state.activeContinueButton, isTrue);

      repository.result =
          Future<Either<Failure, AuthenticationUserEntity>>.value(
            const Left(UnknownFailure(message: 'offline')),
          );
      await cubit.verifyCode();

      expect(cubit.state.isAnyActionLoading, isFalse);
      expect(cubit.state.isVerifyingCode, isFalse);
      expect(cubit.state.isResendingCode, isFalse);
      expect(cubit.state.activeContinueButton, isTrue);
      expect(cubit.state.errorMessage, 'offline');
      expect(cubit.enteredCode, '123456');
    },
  );

  test(
    'clears an invalid code and emits signup navigation on success',
    () async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final VerifyOtpCubit cubit = createVerifyOtpCubit(
        repository,
        flow: VerifyOtpFlow.signUp,
      );
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      cubit.onCodeComplete('123456');
      repository.result =
          Future<Either<Failure, AuthenticationUserEntity>>.value(
            Left(
              InvalidOtpFailure(
                message: 'invalid code',
                rawError: StateError('bad code'),
                stackTrace: StackTrace.current,
              ),
            ),
          );

      await cubit.verifyCode();

      expect(cubit.state.activeContinueButton, isFalse);
      expect(cubit.state.clearText, isTrue);
      expect(cubit.state.errorMessage, 'invalid code');
      expect(cubit.enteredCode, isNull);

      cubit.onCodeComplete('654321');
      repository.result =
          Future<Either<Failure, AuthenticationUserEntity>>.value(
            Right(authenticationPresentationTestUser()),
          );
      await cubit.verifyCode();

      expect(cubit.state, isA<NavigateToHomeAfterEmailVerification>());
      expect(
        repository.invocations.map(
          (Invocation invocation) => invocation.memberName,
        ),
        <Symbol>[#verifyEmailOtp, #verifyEmailOtp],
      );
      expect(repository.invocations.last.namedArguments[#token], '654321');
    },
  );

  testWidgets(
    'explains the original password when the verified account has no attempt marker',
    (WidgetTester tester) async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake()
            ..result = Future<Either<Failure, AuthenticationUserEntity>>.value(
              const Right(
                AuthenticationUserEntity(
                  id: 'existing-user',
                  email: 'person@example.test',
                ),
              ),
            );
      final VerifyOtpCubit cubit = createVerifyOtpCubit(
        repository,
        flow: VerifyOtpFlow.signUp,
      );
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      await tester.pumpWidget(
        authenticationPresentationTestApp(
          content: BlocProvider<VerifyOtpCubit>.value(
            value: cubit,
            child: SizedBox(
              height: 600,
              child: VerifyOtpScreen(
                email: 'person@example.test',
                flow: VerifyOtpFlow.signUp,
                registrationAttemptId: 'current-attempt',
              ),
            ),
          ),
        ),
      );
      cubit.onCodeComplete('123456');
      await cubit.verifyCode();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('This email is already registered'), findsOneWidget);
      expect(
        find.textContaining(
          'password entered in this sign-up attempt was not applied',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('original password'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Continue'),
        ),
        findsOneWidget,
      );
    },
  );

  test('routes password recovery verification with its access token', () async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake()
          ..result = Future<Either<Failure, SessionEntity>>.value(
            Right(authenticationPresentationTestSession()),
          );
    final VerifyOtpCubit cubit = createVerifyOtpCubit(
      repository,
      flow: VerifyOtpFlow.passwordRecovery,
    );
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    cubit.onCodeComplete('123456');

    await cubit.verifyCode();

    expect(cubit.state, isA<NavigateToResetPasswordAfterRecovery>());
    final NavigateToResetPasswordAfterRecovery navigationState =
        cubit.state as NavigateToResetPasswordAfterRecovery;
    expect(navigationState.email, 'person@example.test');
    expect(navigationState.accessToken, 'access-token');
    expect(
      repository.invocations.single.memberName,
      #verifyPasswordRecoveryOtp,
    );
  });

  test('tracks code verification loading independently', () async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    final Completer<Either<Failure, AuthenticationUserEntity>> resultCompleter =
        Completer<Either<Failure, AuthenticationUserEntity>>();
    repository.methodResults[#verifyEmailOtp] = resultCompleter.future;
    final VerifyOtpCubit cubit = createVerifyOtpCubit(
      repository,
      flow: VerifyOtpFlow.signUp,
    );
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    cubit.onCodeComplete('123456');

    final Future<void> verification = cubit.verifyCode();

    expect(cubit.state.isVerifyingCode, isTrue);
    expect(cubit.state.isResendingCode, isFalse);
    expect(cubit.state.isAnyActionLoading, isTrue);

    resultCompleter.complete(Right(authenticationPresentationTestUser()));
    await verification;

    expect(cubit.state.isVerifyingCode, isFalse);
    expect(cubit.state.isResendingCode, isFalse);
  });

  testWidgets('shows verification progress on the Continue action only', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    final Completer<Either<Failure, AuthenticationUserEntity>> resultCompleter =
        Completer<Either<Failure, AuthenticationUserEntity>>();
    repository.methodResults[#verifyEmailOtp] = resultCompleter.future;
    final VerifyOtpCubit cubit = createVerifyOtpCubit(
      repository,
      flow: VerifyOtpFlow.signUp,
    );
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    await tester.pumpWidget(
      authenticationPresentationTestApp(
        content: BlocProvider<VerifyOtpCubit>.value(
          value: cubit,
          child: const SizedBox(
            height: 600,
            child: VerifyOtpScreen(
              email: 'person@example.test',
              flow: VerifyOtpFlow.signUp,
            ),
          ),
        ),
      ),
    );
    cubit.onCodeComplete('123456');

    final Future<void> verification = cubit.verifyCode();
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is CircularProgressIndicator &&
            widget.semanticsLabel == 'Verifying code',
      ),
      findsOneWidget,
    );
    expect(find.text('Resending code'), findsNothing);

    await cubit.close();
    resultCompleter.complete(Right(authenticationPresentationTestUser()));
    await verification;
  });

  testWidgets('tracks code resend loading independently', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    final Completer<Either<Failure, Unit>> resultCompleter =
        Completer<Either<Failure, Unit>>();
    repository.methodResults[#sendPasswordRecoveryEmail] =
        resultCompleter.future;
    final VerifyOtpCubit cubit = createVerifyOtpCubit(
      repository,
      flow: VerifyOtpFlow.passwordRecovery,
    );
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    await tester.pumpWidget(
      authenticationPresentationTestApp(
        content: BlocProvider<VerifyOtpCubit>.value(
          value: cubit,
          child: const SizedBox(
            height: 600,
            child: VerifyOtpScreen(
              email: 'person@example.test',
              flow: VerifyOtpFlow.passwordRecovery,
            ),
          ),
        ),
      ),
    );
    await tester.pump(
      const Duration(seconds: VerifyOtpStates.resendCooldownSeconds),
    );

    final Future<void> resend = cubit.resendCode();

    expect(cubit.state.isResendingCode, isTrue);
    expect(cubit.state.isVerifyingCode, isFalse);
    expect(cubit.state.isAnyActionLoading, isTrue);
    await tester.pump();
    expect(find.text('Resending code'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is CircularProgressIndicator &&
            widget.semanticsLabel == 'Resending code',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is CircularProgressIndicator &&
            widget.semanticsLabel == 'Verifying code',
      ),
      findsNothing,
    );

    await cubit.close();
    resultCompleter.complete(const Right(unit));
    await resend;
  });

  testWidgets(
    'enforces resend cooldown and resets it after a successful resend',
    (WidgetTester tester) async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final VerifyOtpCubit cubit = createVerifyOtpCubit(
        repository,
        flow: VerifyOtpFlow.passwordRecovery,
      );
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      await tester.pumpWidget(
        authenticationPresentationTestApp(content: const SizedBox.shrink()),
      );

      await cubit.resendCode();
      expect(repository.invocations, isEmpty);
      await tester.pump(
        const Duration(seconds: VerifyOtpStates.resendCooldownSeconds),
      );
      expect(cubit.state.seconds, 0);

      repository.result = Future<Either<Failure, Unit>>.value(
        const Left(UnknownFailure(message: 'offline')),
      );
      await cubit.resendCode();

      expect(cubit.state.isResendingCode, isFalse);
      expect(cubit.state.isVerifyingCode, isFalse);
      expect(cubit.state.errorMessage, 'offline');
      expect(cubit.state.seconds, 0);

      repository.result = Future<Either<Failure, Unit>>.value(
        const Right(unit),
      );
      await cubit.resendCode();

      expect(
        repository.invocations.map(
          (Invocation invocation) => invocation.memberName,
        ),
        <Symbol>[#sendPasswordRecoveryEmail, #sendPasswordRecoveryEmail],
      );
      expect(cubit.state.seconds, VerifyOtpStates.resendCooldownSeconds);
      expect(cubit.state.activeContinueButton, isFalse);
      expect(cubit.state.isResendingCode, isFalse);
      expect(cubit.state.isVerifyingCode, isFalse);
    },
  );

  test(
    'cancels pending verification and ignores its result after close',
    () async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final Completer<Either<Failure, AuthenticationUserEntity>>
      resultCompleter = Completer<Either<Failure, AuthenticationUserEntity>>();
      repository.result = resultCompleter.future;
      final VerifyOtpCubit cubit = createVerifyOtpCubit(
        repository,
        flow: VerifyOtpFlow.signUp,
      );
      cubit.onCodeComplete('123456');

      final Future<void> verification = cubit.verifyCode();
      final CancelToken requestCancelToken =
          repository.invocations.single.namedArguments[#cancelToken]!
              as CancelToken;
      await cubit.close();
      expect(requestCancelToken.isCancelled, isTrue);
      resultCompleter.complete(Right(authenticationPresentationTestUser()));
      await verification;

      expect(cubit.state, isNot(isA<NavigateToHomeAfterEmailVerification>()));
    },
  );
}

VerifyOtpCubit createVerifyOtpCubit(
  AuthenticationPresentationRepositoryFake repository, {
  required VerifyOtpFlow flow,
}) {
  return VerifyOtpCubit(
    email: ' person@example.test ',
    flow: flow,
    verifyEmailOtpUseCase: VerifyEmailOtpUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
    verifyPasswordRecoveryOtpUseCase: VerifyPasswordRecoveryOtpUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
    resendEmailVerificationUseCase: ResendEmailVerificationUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
    sendPasswordRecoveryEmailUseCase: SendPasswordRecoveryEmailUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
  );
}
