import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failures.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_anonymously_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_up_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_states.dart';

import 'authentication_presentation_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(setAuthenticationToastMethodHandler);
  tearDownAll(clearAuthenticationToastMethodHandler);

  testWidgets('rejects invalid login fields before calling the use case', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    final RegisterCubit cubit = createRegisterCubit(repository);
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    await tester.pumpWidget(
      authenticationPresentationTestApp(content: registerTestFields(cubit)),
    );

    await cubit.signIn();

    expect(repository.invocations, isEmpty);
    expect(cubit.state.isAnyActionLoading, isFalse);
    expect(cubit.emailCubit.state.isValidField, isFalse);
    expect(cubit.passwordCubit.state.isValidField, isFalse);
  });

  testWidgets(
    'guards duplicate sign-in while loading and emits user navigation',
    (WidgetTester tester) async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final Completer<Either<Failure, AuthenticationUserEntity>>
      resultCompleter = Completer<Either<Failure, AuthenticationUserEntity>>();
      repository.result = resultCompleter.future;
      final RegisterCubit cubit = createRegisterCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      await tester.pumpWidget(
        authenticationPresentationTestApp(content: registerTestFields(cubit)),
      );
      cubit.emailCubit.controller.text = ' person@example.test ';
      cubit.passwordCubit.controller.text = 'correct-password';
      cubit.setRememberMe(true);

      final Future<void> firstRequest = cubit.signIn();
      expect(cubit.state.isAnyActionLoading, isTrue);
      expect(cubit.state.isSigningIn, isTrue);
      expect(cubit.state.isCreatingAccount, isFalse);
      expect(cubit.state.isContinuingAsGuest, isFalse);
      await cubit.signIn();

      expect(repository.invocations, hasLength(1));
      resultCompleter.complete(Right(authenticationPresentationTestUser()));
      await firstRequest;

      expect(cubit.state, isA<NavigateToHomeScreen>());
      final NavigateToHomeScreen navigationState =
          cubit.state as NavigateToHomeScreen;
      expect(navigationState.authenticationUserEntity.id, 'test-user');
      expect(navigationState.rememberMe, isTrue);
      expect(
        repository.invocations.single.namedArguments[#email],
        'person@example.test',
      );
      expect(repository.invocations.single.namedArguments[#rememberMe], isTrue);
      final CancelToken requestCancelToken =
          repository.invocations.single.namedArguments[#cancelToken]!
              as CancelToken;
      expect(requestCancelToken.isCancelled, isTrue);
    },
  );

  testWidgets(
    'requires matching sign-up passwords and emits email navigation',
    (WidgetTester tester) async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final Completer<Either<Failure, Unit>> resultCompleter =
          Completer<Either<Failure, Unit>>();
      repository.result = resultCompleter.future;
      final RegisterCubit cubit = createRegisterCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      await tester.pumpWidget(
        authenticationPresentationTestApp(content: registerTestFields(cubit)),
      );
      cubit.tapsToggle(selectedIndex: RegisterCubit.signUpIndex);

      await cubit.signUp();
      expect(repository.invocations, isEmpty);

      cubit.signUpEmailCubit.controller.text = ' new@example.test ';
      cubit.signUpPasswordCubit.controller.text = 'correct-password';
      cubit.confirmPasswordCubit.controller.text = 'different-password';
      await cubit.signUp();
      expect(repository.invocations, isEmpty);

      cubit.confirmPasswordCubit.controller.text = 'correct-password';
      final Future<void> accountCreation = cubit.signUp();

      expect(cubit.state.isCreatingAccount, isTrue);
      expect(cubit.state.isSigningIn, isFalse);
      expect(cubit.state.isContinuingAsGuest, isFalse);
      expect(cubit.state.isAnyActionLoading, isTrue);

      resultCompleter.complete(const Right(unit));
      await accountCreation;

      expect(cubit.state, isA<NavigateToEmailVerificationScreen>());
      expect(cubit.state.isCreatingAccount, isTrue);
      expect(cubit.state.isSigningIn, isFalse);
      expect(cubit.state.isContinuingAsGuest, isFalse);
      expect(
        (cubit.state as NavigateToEmailVerificationScreen).email,
        'new@example.test',
      );
      expect(
        (cubit.state as NavigateToEmailVerificationScreen)
            .registrationAttemptId,
        isNotEmpty,
      );
      expect(
        repository.invocations.single.memberName,
        #signUpWithEmailAndPassword,
      );
    },
  );

  testWidgets(
    'keeps the login error and explains that email may not be confirmed',
    (WidgetTester tester) async {
      clearAuthenticationToastMethodCalls();
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake()
            ..methodResults[#signInWithEmailAndPassword] =
                Future<Either<Failure, AuthenticationUserEntity>>.value(
                  const Left(
                    InvalidCredentialFailure(
                      message: 'Incorrect email or password',
                      rawError: 'opaque-provider-response',
                      stackTrace: null,
                    ),
                  ),
                );
      final RegisterCubit cubit = createRegisterCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      await tester.pumpWidget(
        authenticationPresentationTestApp(content: registerTestFields(cubit)),
      );
      cubit.emailCubit.controller.text = 'person@example.test';
      cubit.passwordCubit.controller.text = 'wrong-or-unconfirmed-password';

      await cubit.signIn();
      await tester.pump(const Duration(seconds: 5));

      expect(cubit.state, isNot(isA<NavigateToEmailVerificationScreen>()));
      expect(cubit.state.isAnyActionLoading, isFalse);
      expect(repository.invocations, hasLength(1));
      expect(
        repository.invocations.single.memberName,
        #signInWithEmailAndPassword,
      );
      final Map<dynamic, dynamic> toastArguments = Map<dynamic, dynamic>.from(
        authenticationToastMethodCalls.single.arguments as Map,
      );
      expect(
        toastArguments['msg'],
        'Incorrect email or password, or the email is not confirmed.',
      );
    },
  );

  test(
    'emits guest navigation once after anonymous sign-in succeeds',
    () async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      repository.result = Future<Either<Failure, Unit>>.value(
        const Right(unit),
      );
      final RegisterCubit cubit = createRegisterCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      await cubit.continueAsGuest();
      await cubit.continueAsGuest();

      expect(cubit.state, isA<NavigateGuestToHomeScreen>());
      expect(repository.invocations, hasLength(1));
      expect(repository.invocations.single.memberName, #signInAnonymously);
    },
  );

  test('tracks guest continuation separately while it is pending', () async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    final Completer<Either<Failure, Unit>> resultCompleter =
        Completer<Either<Failure, Unit>>();
    repository.methodResults[#signInAnonymously] = resultCompleter.future;
    final RegisterCubit cubit = createRegisterCubit(repository);
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });

    final Future<void> guestContinuation = cubit.continueAsGuest();

    expect(cubit.state.isContinuingAsGuest, isTrue);
    expect(cubit.state.isSigningIn, isFalse);
    expect(cubit.state.isCreatingAccount, isFalse);
    expect(cubit.state.isAnyActionLoading, isTrue);

    resultCompleter.complete(const Right(unit));
    await guestContinuation;

    expect(cubit.state, isA<NavigateGuestToHomeScreen>());
    expect(cubit.state.isContinuingAsGuest, isTrue);
  });

  testWidgets('recovers to an idle state after a sign-in failure', (
    WidgetTester tester,
  ) async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    repository.result = Future<Either<Failure, AuthenticationUserEntity>>.value(
      const Left(UnknownFailure(message: 'offline')),
    );
    final RegisterCubit cubit = createRegisterCubit(repository);
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });
    await tester.pumpWidget(
      authenticationPresentationTestApp(content: registerTestFields(cubit)),
    );
    cubit.emailCubit.controller.text = 'person@example.test';
    cubit.passwordCubit.controller.text = 'correct-password';
    await cubit.signIn();

    expect(cubit.state, isA<RegisterStates>());
    expect(cubit.state.isAnyActionLoading, isFalse);
    expect(repository.invocations, hasLength(1));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'cancels an in-flight sign-in and disposes owned fields on close',
    (WidgetTester tester) async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final Completer<Either<Failure, AuthenticationUserEntity>>
      resultCompleter = Completer<Either<Failure, AuthenticationUserEntity>>();
      repository.result = resultCompleter.future;
      final RegisterCubit cubit = createRegisterCubit(repository);
      await tester.pumpWidget(
        authenticationPresentationTestApp(content: registerTestFields(cubit)),
      );
      cubit.emailCubit.controller.text = 'person@example.test';
      cubit.passwordCubit.controller.text = 'correct-password';

      final Future<void> signIn = cubit.signIn();
      final CancelToken requestCancelToken =
          repository.invocations.single.namedArguments[#cancelToken]!
              as CancelToken;
      await cubit.close();
      expect(requestCancelToken.isCancelled, isTrue);
      expect(cubit.emailCubit.isClosed, isTrue);
      expect(cubit.passwordCubit.isClosed, isTrue);
      expect(cubit.signUpEmailCubit.isClosed, isTrue);
      expect(cubit.signUpPasswordCubit.isClosed, isTrue);
      expect(cubit.confirmPasswordCubit.isClosed, isTrue);

      resultCompleter.complete(Right(authenticationPresentationTestUser()));
      await signIn;

      expect(cubit.state, isNot(isA<NavigateToHomeScreen>()));
    },
  );
}

RegisterCubit createRegisterCubit(
  AuthenticationPresentationRepositoryFake repository,
) {
  return RegisterCubit(
    emailCubit: EmailFormFieldCubit(),
    passwordCubit: PasswordFormFieldCubit(),
    signUpEmailCubit: EmailFormFieldCubit(),
    signUpPasswordCubit: PasswordFormFieldCubit(),
    confirmPasswordCubit: PasswordFormFieldCubit(),
    signInWithEmailAndPasswordUseCase: SignInWithEmailAndPasswordUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
    signUpWithEmailAndPasswordUseCase: SignUpWithEmailAndPasswordUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
    signInAnonymouslyUseCase: SignInAnonymouslyUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
  );
}

Widget registerTestFields(RegisterCubit cubit) {
  return Column(
    children: [
      EmailFormField(cubit: cubit.emailCubit, isEnabled: true),
      PasswordFormField(
        cubit: cubit.passwordCubit,
        isEnabled: true,
        isConfirmPassword: false,
        hasLabel: true,
      ),
      EmailFormField(cubit: cubit.signUpEmailCubit, isEnabled: true),
      PasswordFormField(
        cubit: cubit.signUpPasswordCubit,
        isEnabled: true,
        isConfirmPassword: false,
        hasLabel: true,
      ),
      PasswordFormField(
        cubit: cubit.confirmPasswordCubit,
        isEnabled: true,
        isConfirmPassword: true,
        hasLabel: true,
        matchWithController: cubit.signUpPasswordCubit.controller,
      ),
    ],
  );
}
