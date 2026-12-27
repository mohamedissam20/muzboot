import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/reset_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_states.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_states.dart';

import 'authentication_presentation_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(setAuthenticationToastMethodHandler);
  tearDownAll(clearAuthenticationToastMethodHandler);

  testWidgets(
    'validates and trims the recovery email while blocking duplicates',
    (WidgetTester tester) async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final Completer<Either<Failure, Unit>> resultCompleter =
          Completer<Either<Failure, Unit>>();
      repository.result = resultCompleter.future;
      final EmailFormFieldCubit emailCubit = EmailFormFieldCubit();
      final ForgetPasswordCubit cubit = ForgetPasswordCubit(
        emailCubit: emailCubit,
        sendPasswordRecoveryEmailUseCase: SendPasswordRecoveryEmailUseCase(
          authenticationRepositoryAbstraction: repository,
        ),
      );
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      await tester.pumpWidget(
        authenticationPresentationTestApp(
          content: EmailFormField(cubit: emailCubit, isEnabled: true),
        ),
      );

      await cubit.sendRecoveryCode();
      expect(repository.invocations, isEmpty);

      emailCubit.controller.text = ' person@example.test ';
      final Future<void> firstRequest = cubit.sendRecoveryCode();
      expect(cubit.state.startLoading, isTrue);
      await cubit.sendRecoveryCode();
      expect(repository.invocations, hasLength(1));

      resultCompleter.complete(const Right(unit));
      await firstRequest;

      expect(cubit.state, isA<NavigateToRecoveryOtpScreen>());
      expect(
        (cubit.state as NavigateToRecoveryOtpScreen).email,
        'person@example.test',
      );
      expect(
        repository.invocations.single.namedArguments[#email],
        'person@example.test',
      );
      final CancelToken requestCancelToken =
          repository.invocations.single.namedArguments[#cancelToken]!
              as CancelToken;
      expect(requestCancelToken.isCancelled, isTrue);
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('returns to idle after a recovery request failure', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake()
          ..result = Future<Either<Failure, Unit>>.value(
            const Left(UnknownFailure(message: 'network unavailable')),
          );
    final EmailFormFieldCubit emailCubit = EmailFormFieldCubit();
    final ForgetPasswordCubit cubit = ForgetPasswordCubit(
      emailCubit: emailCubit,
      sendPasswordRecoveryEmailUseCase: SendPasswordRecoveryEmailUseCase(
        authenticationRepositoryAbstraction: repository,
      ),
    );
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    await tester.pumpWidget(
      authenticationPresentationTestApp(
        content: EmailFormField(cubit: emailCubit, isEnabled: true),
      ),
    );
    emailCubit.controller.text = 'person@example.test';

    await cubit.sendRecoveryCode();

    expect(cubit.state, isA<ForgetPasswordStates>());
    expect(cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'validates matching reset passwords before updating credentials',
    (WidgetTester tester) async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake()
            ..result = Future<Either<Failure, AuthenticationUserEntity>>.value(
              Right(authenticationPresentationTestUser()),
            );
      final PasswordFormFieldCubit newPasswordCubit = PasswordFormFieldCubit();
      final PasswordFormFieldCubit confirmPasswordCubit =
          PasswordFormFieldCubit();
      final ResetPasswordCubit cubit = ResetPasswordCubit(
        accessToken: 'recovery-access-token',
        resetPasswordUseCase: ResetPasswordUseCase(
          authenticationRepositoryAbstraction: repository,
        ),
        newPasswordCubit: newPasswordCubit,
        confirmNewPasswordCubit: confirmPasswordCubit,
      );
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      await tester.pumpWidget(
        authenticationPresentationTestApp(
          content: Column(
            children: [
              PasswordFormField(
                cubit: newPasswordCubit,
                isEnabled: true,
                isConfirmPassword: false,
                hasLabel: true,
              ),
              PasswordFormField(
                cubit: confirmPasswordCubit,
                isEnabled: true,
                isConfirmPassword: true,
                hasLabel: true,
                matchWithController: newPasswordCubit.controller,
              ),
            ],
          ),
        ),
      );

      newPasswordCubit.controller.text = 'new-password';
      confirmPasswordCubit.controller.text = 'different-password';
      await cubit.resetPassword();
      expect(repository.invocations, isEmpty);

      confirmPasswordCubit.controller.text = 'new-password';
      await cubit.resetPassword();

      expect(cubit.state, isA<NavigateToSignInAfterPasswordReset>());
      expect(repository.invocations.single.memberName, #resetPassword);
      expect(
        repository.invocations.single.namedArguments[#accessToken],
        'recovery-access-token',
      );
      expect(
        repository.invocations.single.namedArguments[#password],
        'new-password',
      );
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('clears loading after a password update failure', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake()
          ..result = Future<Either<Failure, AuthenticationUserEntity>>.value(
            const Left(UnknownFailure(message: 'offline')),
          );
    final PasswordFormFieldCubit newPasswordCubit = PasswordFormFieldCubit();
    final PasswordFormFieldCubit confirmPasswordCubit =
        PasswordFormFieldCubit();
    final ResetPasswordCubit cubit = ResetPasswordCubit(
      accessToken: 'recovery-access-token',
      resetPasswordUseCase: ResetPasswordUseCase(
        authenticationRepositoryAbstraction: repository,
      ),
      newPasswordCubit: newPasswordCubit,
      confirmNewPasswordCubit: confirmPasswordCubit,
    );
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    await tester.pumpWidget(
      authenticationPresentationTestApp(
        content: Column(
          children: [
            PasswordFormField(
              cubit: newPasswordCubit,
              isEnabled: true,
              isConfirmPassword: false,
              hasLabel: true,
            ),
            PasswordFormField(
              cubit: confirmPasswordCubit,
              isEnabled: true,
              isConfirmPassword: true,
              hasLabel: true,
              matchWithController: newPasswordCubit.controller,
            ),
          ],
        ),
      ),
    );
    newPasswordCubit.controller.text = 'new-password';
    confirmPasswordCubit.controller.text = 'new-password';

    await cubit.resetPassword();

    expect(cubit.state, isA<ResetPasswordStates>());
    expect(cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('cancels the password recovery request when its Cubit closes', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    final Completer<Either<Failure, Unit>> resultCompleter =
        Completer<Either<Failure, Unit>>();
    repository.result = resultCompleter.future;
    final EmailFormFieldCubit emailCubit = EmailFormFieldCubit();
    final ForgetPasswordCubit cubit = ForgetPasswordCubit(
      emailCubit: emailCubit,
      sendPasswordRecoveryEmailUseCase: SendPasswordRecoveryEmailUseCase(
        authenticationRepositoryAbstraction: repository,
      ),
    );
    await tester.pumpWidget(
      authenticationPresentationTestApp(
        content: EmailFormField(cubit: emailCubit, isEnabled: true),
      ),
    );
    emailCubit.controller.text = 'person@example.test';

    final Future<void> recovery = cubit.sendRecoveryCode();
    final CancelToken requestCancelToken =
        repository.invocations.single.namedArguments[#cancelToken]!
            as CancelToken;
    await cubit.close();
    expect(requestCancelToken.isCancelled, isTrue);
    expect(emailCubit.isClosed, isTrue);

    resultCompleter.complete(const Right(unit));
    await recovery;

    expect(cubit.state, isNot(isA<NavigateToRecoveryOtpScreen>()));
  });

  testWidgets('cancels the password reset request and closes owned fields', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    final Completer<Either<Failure, AuthenticationUserEntity>> resultCompleter =
        Completer<Either<Failure, AuthenticationUserEntity>>();
    repository.result = resultCompleter.future;
    final PasswordFormFieldCubit newPasswordCubit = PasswordFormFieldCubit();
    final PasswordFormFieldCubit confirmPasswordCubit =
        PasswordFormFieldCubit();
    final ResetPasswordCubit cubit = ResetPasswordCubit(
      accessToken: 'recovery-access-token',
      resetPasswordUseCase: ResetPasswordUseCase(
        authenticationRepositoryAbstraction: repository,
      ),
      newPasswordCubit: newPasswordCubit,
      confirmNewPasswordCubit: confirmPasswordCubit,
    );
    await tester.pumpWidget(
      authenticationPresentationTestApp(
        content: Column(
          children: [
            PasswordFormField(
              cubit: newPasswordCubit,
              isEnabled: true,
              isConfirmPassword: false,
              hasLabel: true,
            ),
            PasswordFormField(
              cubit: confirmPasswordCubit,
              isEnabled: true,
              isConfirmPassword: true,
              hasLabel: true,
              matchWithController: newPasswordCubit.controller,
            ),
          ],
        ),
      ),
    );
    newPasswordCubit.controller.text = 'new-password';
    confirmPasswordCubit.controller.text = 'new-password';

    final Future<void> reset = cubit.resetPassword();
    final CancelToken requestCancelToken =
        repository.invocations.single.namedArguments[#cancelToken]!
            as CancelToken;
    await cubit.close();
    expect(requestCancelToken.isCancelled, isTrue);
    expect(newPasswordCubit.isClosed, isTrue);
    expect(confirmPasswordCubit.isClosed, isTrue);

    resultCompleter.complete(Right(authenticationPresentationTestUser()));
    await reset;

    expect(cubit.state, isNot(isA<NavigateToSignInAfterPasswordReset>()));
  });
}
