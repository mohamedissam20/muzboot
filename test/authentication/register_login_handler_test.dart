import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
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
      fixture.cubit.emailFormFieldCubit.controller.text = 'not-an-email';
      fixture.cubit.passwordFormFieldCubit.controller.text = '12345';

      await fixture.cubit.login();

      expect(fixture.repository.loginCalls, 0);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.emailFormFieldCubit.shake, isTrue);
      expect(fixture.cubit.passwordFormFieldCubit.shake, isTrue);
    });

    testWidgets('trims the email and completes login with user and likes', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.emailFormFieldCubit.controller.text =
          '  test@example.test  ';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.cubit.remindMeLater(true);

      await fixture.cubit.login();

      expect(fixture.repository.email, 'test@example.test');
      expect(fixture.repository.password, 'secret1');
      expect(fixture.userRepository.getUserCalls, 1);
      expect(fixture.userRepository.getLikesCalls, 1);
      expect(fixture.userRepository.getUserAccessToken, 'test-access-token');
      expect(fixture.userRepository.getUserId, 'test-user-id');
      expect(fixture.userRepository.getLikesAccessToken, 'test-access-token');
      expect(fixture.userRepository.getLikesUserId, 'test-user-id');
      expect(fixture.repository.calls, [
        (rememberMe: true, refreshToken: 'test-refresh-token'),
      ]);
      expect(fixture.repository.loginCancelToken?.isCancelled, isTrue);
      expect(fixture.userRepository.getUserCancelToken?.isCancelled, isTrue);
      expect(fixture.userRepository.getLikesCancelToken?.isCancelled, isTrue);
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
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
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
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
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
      expect(fixture.userRepository.getUserCalls, 0);
      expect(fixture.repository.calls, isEmpty);
      await pumpToastTimer(tester);
    });

    testWidgets('does not continue when loading the profile fails', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.userRepository.getUserCall = () async => Left(
        ServerFailure(
          rawError: StateError('profile service unavailable'),
          stackTrace: StackTrace.current,
        ),
      );

      await fixture.cubit.login();

      expect(fixture.userRepository.getLikesCalls, 0);
      expect(fixture.repository.cleanupCalls, 0);
      expect(fixture.repository.calls, isEmpty);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      await pumpToastTimer(tester);
    });

    testWidgets('cleans an orphaned auth account after a missing profile', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.userRepository.getUserCall = () async => Left(
        NotFoundFailure(
          rawError: StateError('profile not found'),
          stackTrace: StackTrace.current,
        ),
      );

      await fixture.cubit.login();

      expect(fixture.repository.cleanupCalls, 1);
      expect(fixture.repository.cleanupAccessToken, 'test-access-token');
      expect(fixture.repository.cleanupUserId, 'test-user-id');
      expect(fixture.repository.cleanupCancelToken?.isCancelled, isTrue);
      expect(fixture.repository.calls, isEmpty);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      await pumpToastTimer(tester);
    });

    testWidgets('surfaces cleanup failure without navigating', (tester) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.userRepository.getUserCall = () async => Left(
        NotFoundFailure(
          rawError: StateError('profile not found'),
          stackTrace: StackTrace.current,
        ),
      );
      fixture.repository.cleanupCall = () async => Left(
        ServerFailure(
          rawError: StateError('cleanup service unavailable'),
          stackTrace: StackTrace.current,
        ),
      );

      await fixture.cubit.login();

      expect(fixture.repository.cleanupCalls, 1);
      expect(fixture.cubit.state.startLoading, isFalse);
      expect(fixture.cubit.state, isNot(isA<NavigateToHomeScreen>()));
      await pumpToastTimer(tester);
    });

    testWidgets('does not persist the session when likes fail', (tester) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      await pumpLoginForms(tester, fixture);
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.userRepository.getLikesCall = () async => Left(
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
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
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
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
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
      expect(fixture.userRepository.getUserCalls, 0);
    });

    testWidgets(
      'does not persist when the profile request resolves after close',
      (tester) async {
        final RegisterTestFixture fixture = RegisterTestFixture();
        await pumpLoginForms(tester, fixture);
        fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
        fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
        final Completer<Either<Failure, UserEntity>> completer =
            Completer<Either<Failure, UserEntity>>();
        fixture.userRepository.getUserCall = () {
          fixture.userRepository.getUserCancelToken!.whenCancel.then((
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
            fixture.userRepository.getUserCancelToken;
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
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      fixture.cubit.remindMeLater(true);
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
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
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
      expect(fixture.userRepository.getUserCalls, 0);
      await pumpToastTimer(tester);

      await fixture.cubit.login();

      expect(attemptCount, 2);
      expect(fixture.repository.loginCalls, 2);
      expect(fixture.cubit.state, isA<NavigateToHomeScreen>());
    });

    testWidgets('cancels the favorites request when Register closes', (
      tester,
    ) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      await pumpLoginForms(tester, fixture);
      fixture.cubit.emailFormFieldCubit.controller.text = 'test@example.test';
      fixture.cubit.passwordFormFieldCubit.controller.text = 'secret1';
      final Completer<Either<Failure, List<ProductAddressHeadersEntity>>>
      likesCompleter =
          Completer<Either<Failure, List<ProductAddressHeadersEntity>>>();
      fixture.userRepository.getLikesCall = () {
        fixture.userRepository.getLikesCancelToken!.whenCancel.then((
          cancelReason,
        ) {
          if (likesCompleter.isCompleted) return;
          likesCompleter.complete(
            Left(
              CancelledRequestFailure(
                rawError: StateError('cancelled after screen close'),
                stackTrace: StackTrace.current,
              ),
            ),
          );
        });
        return likesCompleter.future;
      };

      final Future<void> login = fixture.cubit.login();
      await tester.pump();
      final CancelToken? cancelToken =
          fixture.userRepository.getLikesCancelToken;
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
                key: fixture.cubit.emailFormFieldCubit.formKey,
                child: TextFormField(
                  controller: fixture.cubit.emailFormFieldCubit.controller,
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
