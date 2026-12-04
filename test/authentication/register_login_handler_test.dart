import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import 'register_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel toastChannel = MethodChannel(
    'PonnamKarthik/fluttertoast',
  );

  setUp(() {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, (ignoredValue) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  group('Register login handler', () {
    testWidgets('does not submit without mounted forms or valid data', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);

      await fixture.cubit.login();
      expect(fixture.repository.loginCalls, 0);

      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'not-an-email';
      fixture.cubit.passwordFormFieldCubit.controller.text = '12345';

      await fixture.cubit.login();

      expect(fixture.repository.loginCalls, 0);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.uniqueEmailFormFieldCubit.shake, isTrue);
      expect(fixture.cubit.passwordFormFieldCubit.shake, isTrue);
    });

    testWidgets('trims the email and completes login with user and likes', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text =
          '  test@example.test  ';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.cubit.setRememberMe(true);

      await fixture.cubit.login();

      expect(fixture.repository.email, 'test@example.test');
      expect(fixture.repository.password, 'secret1');
      expect(fixture.userRepository.getUserDataCalls, 1);
      expect(fixture.userRepository.accessToken, 'test-access-token');
      expect(fixture.userRepository.userId, 'test-user-id');
      expect(fixture.repository.calls, [
        (rememberMe: true, refreshToken: 'test-refresh-token'),
      ]);
      expect(fixture.repository.loginCancelToken?.isCancelled, isTrue);
      expect(
        fixture.userRepository.getUserDataCancelToken?.isCancelled,
        isTrue,
      );
      expect(AppConstants.accessToken, 'test-access-token');
      expect(AppConstants.refreshToken, 'test-refresh-token');
      expect(fixture.cubit.state, isA<NavigateToHomeScreen>());
      expect(
        (fixture.cubit.state as NavigateToHomeScreen)
            .userDataEntity
            .userEntity
            .id,
        'test-user-id',
      );
    });

    testWidgets('leaves remember-me disabled by default after login', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';

      await fixture.cubit.login();

      expect(fixture.repository.calls, [
        (rememberMe: false, refreshToken: 'test-refresh-token'),
      ]);
      expect(fixture.cubit.state, isA<NavigateToHomeScreen>());
    });

    testWidgets('resets loading after invalid credentials', (tester) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.repository.loginCall = () async => Left(
        InvalidCredentialFailure(
          rawError: StateError('invalid credentials'),
          stackTrace: StackTrace.current,
        ),
      );

      await fixture.cubit.login();

      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      expect(fixture.userRepository.getUserDataCalls, 0);
      expect(fixture.repository.calls, isEmpty);
      await pumpToastTimer(tester);
    });

    testWidgets('does not continue when loading the profile fails', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.userRepository.getUserDataCall = () async => Left(
        ServerFailure(
          rawError: StateError('profile service unavailable'),
          stackTrace: StackTrace.current,
        ),
      );

      await fixture.cubit.login();

      expect(fixture.userRepository.getUserDataCalls, 1);
      expect(fixture.repository.calls, isEmpty);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      await pumpToastTimer(tester);
    });

    testWidgets(
      'does not persist after the combined workflow cleans a missing profile',
      (tester) async {
        final RegisterTestFixture fixture = RegisterTestFixture();
        addTearDown(fixture.close);
        await pumpLoginForms(tester, fixture);
        fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
        fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
        fixture.userRepository.getUserDataCall = () async => Left(
          NotFoundFailure(
            rawError: StateError('profile not found'),
            stackTrace: StackTrace.current,
          ),
        );

        await fixture.cubit.login();

        expect(fixture.userRepository.getUserDataCalls, 1);
        expect(fixture.repository.calls, isEmpty);
        expect(fixture.cubit.state.startLoading, isFalse);
        expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
        await pumpToastTimer(tester);
      },
    );

    testWidgets('surfaces combined-workflow cleanup failure', (tester) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.userRepository.getUserDataCall = () async => Left(
        ServerFailure(
          rawError: StateError('cleanup service unavailable'),
          stackTrace: StackTrace.current,
        ),
      );

      await fixture.cubit.login();

      expect(fixture.userRepository.getUserDataCalls, 1);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      await pumpToastTimer(tester);
    });

    testWidgets('does not persist the session when likes fail', (tester) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.userRepository.getUserDataCall = () async => Left(
        ServerFailure(
          rawError: StateError('likes unavailable'),
          stackTrace: StackTrace.current,
        ),
      );

      await fixture.cubit.login();

      expect(fixture.repository.calls, isEmpty);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      await pumpToastTimer(tester);
    });

    testWidgets('ignores repeated taps while a login request is pending', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      final Completer<Either<Failure, LoginOrSignUpResultEntity>> completer =
          Completer<Either<Failure, LoginOrSignUpResultEntity>>();
      fixture.repository.loginCall = () => completer.future;

      final Future<void> firstLogin = fixture.cubit.login();
      final Future<void> secondLogin = fixture.cubit.login();

      expect(fixture.repository.loginCalls, 1);
      expect(fixture.cubit.state.startLoading, isTrue);
      completer.complete(
        const Right(
          LoginOrSignUpResultEntity(
            accessToken: 'test-access-token',
            refreshToken: 'test-refresh-token',
            createdId: 'test-user-id',
          ),
        ),
      );
      await Future.wait([firstLogin, secondLogin]);

      expect(fixture.cubit.state, isA<NavigateToHomeScreen>());
      expect(fixture.repository.loginCalls, 1);
    });

    testWidgets('cancels the sign-in request when Register closes', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      final Completer<Either<Failure, LoginOrSignUpResultEntity>> completer =
          Completer<Either<Failure, LoginOrSignUpResultEntity>>();
      fixture.repository.loginCall = () {
        fixture.repository.loginCancelToken!.whenCancel.then((ignoredValue) {
          if (completer.isCompleted) return;
          completer.complete(
            Left(
              CancelledRequestFailure(
                rawError: StateError('cancelled after screen close'),
                stackTrace: StackTrace.current,
              ),
            ),
          );
        });
        return completer.future;
      };

      final Future<void> login = fixture.cubit.login();
      final CancelToken? cancelToken = fixture.repository.loginCancelToken;
      await tester.pumpWidget(const SizedBox.shrink());
      final Future<void> close = fixture.cubit.close();
      await tester.pump();
      expect(cancelToken?.isCancelled, isTrue);
      await login;
      await pumpClose(tester);
      await waitForCubitClose(tester, close);

      expect(cancelToken?.isCancelled, isTrue);
      expect(fixture.userRepository.getUserDataCalls, 0);
    });

    testWidgets(
      'does not persist when the profile request resolves after close',
      (tester) async {
        final RegisterTestFixture fixture = RegisterTestFixture();
        await pumpLoginForms(tester, fixture);
        fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
        fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
        final Completer<Either<Failure, UserDataEntity>> completer =
            Completer<Either<Failure, UserDataEntity>>();
        fixture.userRepository.getUserDataCall = () {
          fixture.userRepository.getUserDataCancelToken!.whenCancel.then((
            ignoredValue,
          ) {
            completer.complete(
              Left(
                CancelledRequestFailure(
                  rawError: StateError('cancelled after screen close'),
                  stackTrace: StackTrace.current,
                ),
              ),
            );
          });
          return completer.future;
        };

        final Future<void> login = fixture.cubit.login();
        await tester.pump();
        final CancelToken? cancelToken =
            fixture.userRepository.getUserDataCancelToken;
        await tester.pumpWidget(const SizedBox.shrink());
        final Future<void> close = fixture.cubit.close();
        await tester.pump();
        expect(cancelToken?.isCancelled, isTrue);
        await login;
        await pumpClose(tester);
        await waitForCubitClose(tester, close);

        expect(cancelToken?.isCancelled, isTrue);
        expect(fixture.repository.calls, isEmpty);
      },
    );

    testWidgets('does not navigate when session persistence fails', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.cubit.setRememberMe(true);
      fixture.repository.persistCall =
          ({required rememberMe, required refreshToken}) async =>
              Left(UnknownFailure(message: 'secure storage unavailable'));

      await fixture.cubit.login();

      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(AppConstants.accessToken, isNull);
      expect(AppConstants.refreshToken, isNull);
      await pumpToastTimer(tester);
    });

    testWidgets('allows retry after an authentication failure', (tester) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';

      int attemptCount = 0;
      fixture.repository.loginCall = () {
        attemptCount++;
        if (attemptCount == 1) {
          return Future<Either<Failure, LoginOrSignUpResultEntity>>.value(
            Left(
              ServerFailure(
                rawError: StateError('temporary authentication failure'),
                stackTrace: StackTrace.current,
              ),
            ),
          );
        }
        return Future<Either<Failure, LoginOrSignUpResultEntity>>.value(
          const Right(
            LoginOrSignUpResultEntity(
              accessToken: 'test-access-token',
              refreshToken: 'test-refresh-token',
              createdId: 'test-user-id',
            ),
          ),
        );
      };

      await fixture.cubit.login();

      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      expect(fixture.userRepository.getUserDataCalls, 0);
      await pumpToastTimer(tester);

      await fixture.cubit.login();

      expect(attemptCount, 2);
      expect(fixture.repository.loginCalls, 2);
      expect(fixture.cubit.state, isA<NavigateToHomeScreen>());
    });

    testWidgets('cancels the account-data request when Register closes', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      await pumpLoginForms(tester, fixture);
      fixture.cubit.uniqueEmailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      final Completer<Either<Failure, UserDataEntity>> userDataCompleter =
          Completer<Either<Failure, UserDataEntity>>();
      fixture.userRepository.getUserDataCall = () {
        fixture.userRepository.getUserDataCancelToken!.whenCancel.then((
          cancelReason,
        ) {
          if (userDataCompleter.isCompleted) return;
          userDataCompleter.complete(
            Left(
              CancelledRequestFailure(
                rawError: StateError('cancelled after screen close'),
                stackTrace: StackTrace.current,
              ),
            ),
          );
        });
        return userDataCompleter.future;
      };

      final Future<void> login = fixture.cubit.login();
      await tester.pump();
      final CancelToken? cancelToken =
          fixture.userRepository.getUserDataCancelToken;
      await tester.pumpWidget(const SizedBox.shrink());
      final Future<void> close = fixture.cubit.close();
      await tester.pump();

      expect(cancelToken?.isCancelled, isTrue);
      await login;
      await pumpClose(tester);
      await waitForCubitClose(tester, close);

      expect(fixture.repository.calls, isEmpty);
      expect(fixture.cubit.isClosed, isTrue);
    });
  });
}

Future<void> pumpLoginForms(
  WidgetTester tester,
  RegisterTestFixture fixture,
) async {
  addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, child) => MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Form(
                key: fixture.cubit.uniqueEmailFormFieldCubit.formKey,
                child: TextFormField(
                  controller: fixture.cubit.uniqueEmailFormFieldCubit.controller,
                  validator: (value) =>
                      value == 'test@example.test' ||
                          value == '  test@example.test  '
                      ? null
                      : 'invalid email',
                ),
              ),
              Form(
                key: fixture.cubit.passwordFormFieldCubit.formKey,
                child: TextFormField(
                  controller: fixture.cubit.passwordFormFieldCubit.controller,
                  validator: (value) =>
                      value == 'secret1' ? null : 'invalid password',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> pumpToastTimer(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
}

Future<void> pumpClose(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

Future<void> waitForCubitClose(WidgetTester tester, Future<void> close) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await close;
}
