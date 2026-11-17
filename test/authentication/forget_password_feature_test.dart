import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/forget_password/presentation/controller/forget_password_cubit.dart';

import 'forget_password_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel toastChannel = MethodChannel(
    'PonnamKarthik/fluttertoast',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          toastChannel,
          (MethodCall call) async => true,
        );
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  setUp(resetVerifiedEmailTestState);

  testWidgets(
    'a previously verified email waits for Continue before opening reset password',
    (WidgetTester tester) async {
      const String email = 'person@example.test';
      AppConstants.verifiedEmails.add(email);
      final FakeForgetPasswordRepository repository =
          FakeForgetPasswordRepository();
      final ForgetPasswordCubit cubit = createForgetPasswordCubit(repository);
      final GoRouter router = createForgetPasswordTestRouter(cubit: cubit);

      await tester.pumpWidget(
        buildForgetPasswordTestApp(router, brightness: Brightness.dark),
      );
      await tester.enterText(find.byType(TextFormField), email);
      await tester.pumpAndSettle();

      expect(cubit.emailCubit.state.emailVerificationStatus.name, 'verified');
      expect(find.text('check-mail:$email:true'), findsNothing);
      expect(find.text('Continue'), findsOneWidget);
      expect(repository.checkCalls, 0);
      expect(
        tester
            .getSemantics(find.byType(TextFormField))
            .getSemanticsData()
            .flagsCollection
            .isTextField,
        isTrue,
      );

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('reset:$email'), findsOneWidget);
      expect(find.text('check-mail:$email:true'), findsNothing);
      expect(tester.takeException(), isNull);

      await closeForgetPasswordTestApp(
        tester: tester,
        router: router,
        cubit: cubit,
      );
    },
  );

  testWidgets('a valid email that exists opens Check Mail with reset purpose', (
    WidgetTester tester,
  ) async {
    final FakeForgetPasswordRepository repository =
        FakeForgetPasswordRepository()..checkResult = const Right(true);
    final ForgetPasswordCubit cubit = createForgetPasswordCubit(repository);
    final GoRouter router = createForgetPasswordTestRouter(cubit: cubit);

    await tester.pumpWidget(buildForgetPasswordTestApp(router));
    await tester.enterText(find.byType(TextFormField), 'account@example.test');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();

    expect(repository.checkCalls, 1);
    expect(repository.checkedEmails, ['account@example.test']);
    expect(find.text('check-mail:account@example.test:true'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await closeForgetPasswordTestApp(
      tester: tester,
      router: router,
      cubit: cubit,
    );
  });

  testWidgets('an invalid email never reaches the existence service', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(280, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 210);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final FakeForgetPasswordRepository repository =
        FakeForgetPasswordRepository();
    final ForgetPasswordCubit cubit = createForgetPasswordCubit(repository);
    final GoRouter router = createForgetPasswordTestRouter(cubit: cubit);

    await tester.pumpWidget(
      buildForgetPasswordTestApp(router, brightness: Brightness.dark),
    );
    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(repository.checkCalls, 0);
    expect(tester.takeException(), isNull);

    await closeForgetPasswordTestApp(
      tester: tester,
      router: router,
      cubit: cubit,
    );
  });

  testWidgets('an email that does not exist cannot proceed to Check Mail', (
    WidgetTester tester,
  ) async {
    final FakeForgetPasswordRepository repository =
        FakeForgetPasswordRepository()..checkResult = const Right(false);
    final ForgetPasswordCubit cubit = createForgetPasswordCubit(repository);
    final GoRouter router = createForgetPasswordTestRouter(cubit: cubit);

    await tester.pumpWidget(buildForgetPasswordTestApp(router));
    await tester.enterText(find.byType(TextFormField), 'unknown@example.test');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();

    expect(repository.checkCalls, 1);
    expect(find.text('This email is not exists'), findsOneWidget);
    expect(find.text('check-mail:unknown@example.test:true'), findsNothing);
    expect(repository.verificationEmailCalls, 0);
    expect(repository.resetEmailCalls, 0);
    expect(tester.takeException(), isNull);

    await closeForgetPasswordTestApp(
      tester: tester,
      router: router,
      cubit: cubit,
    );
  });

  testWidgets('a failed existence check can be retried successfully', (
    WidgetTester tester,
  ) async {
    final FakeForgetPasswordRepository repository =
        FakeForgetPasswordRepository()
          ..checkResult = const Left(UnknownFailure(message: 'offline'));
    final ForgetPasswordCubit cubit = createForgetPasswordCubit(repository);
    final GoRouter router = createForgetPasswordTestRouter(cubit: cubit);

    await tester.pumpWidget(buildForgetPasswordTestApp(router));
    await tester.enterText(find.byType(TextFormField), 'account@example.test');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();

    expect(repository.checkCalls, 1);
    expect(repository.checkTokens.single.isCancelled, isTrue);
    expect(find.text('check-mail:account@example.test:true'), findsNothing);
    expect(find.text('Send verification code'), findsOneWidget);

    repository.checkResult = const Right(true);
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();

    expect(repository.checkCalls, 2);
    expect(repository.checkTokens, hasLength(2));
    expect(
      repository.checkTokens.first,
      isNot(same(repository.checkTokens.last)),
    );
    expect(
      repository.checkTokens.every((CancelToken token) => token.isCancelled),
      isTrue,
    );
    expect(find.text('check-mail:account@example.test:true'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    await closeForgetPasswordTestApp(
      tester: tester,
      router: router,
      cubit: cubit,
    );
  });

  testWidgets(
    'duplicate taps share one pending check, and closing cancels it',
    (WidgetTester tester) async {
      final Completer<Either<Failure, bool>> pendingCheck =
          Completer<Either<Failure, bool>>();
      final FakeForgetPasswordRepository repository =
          FakeForgetPasswordRepository()..pendingCheck = pendingCheck;
      final ForgetPasswordCubit cubit = createForgetPasswordCubit(repository);
      final GoRouter router = createForgetPasswordTestRouter(cubit: cubit);

      await tester.pumpWidget(buildForgetPasswordTestApp(router));
      await tester.enterText(
        find.byType(TextFormField),
        'account@example.test',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send verification code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final CancelToken requestToken =
          cubit.emailCubit.uniqueEmailFormFieldCubit.checkEmailExistenceCancelToken!;
      expect(find.text('Checking email…'), findsOneWidget);
      final ElevatedButton pendingButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Checking email…'),
      );
      expect(pendingButton.onPressed, isNull);
      expect(repository.checkCalls, 1);
      expect(repository.checkTokens.single, same(requestToken));

      await cubit.emailCubit.verifyEmail(isEmailShouldBeExists: true);
      expect(repository.checkCalls, 1);

      await closeForgetPasswordTestApp(
        tester: tester,
        router: router,
        cubit: cubit,
      );
      expect(requestToken.isCancelled, isTrue);
      expect(cubit.emailCubit.isClosed, isTrue);
      expect(cubit.emailCubit.uniqueEmailFormFieldCubit.isClosed, isTrue);

      pendingCheck.complete(const Right(true));
      await tester.pumpAndSettle();
      expect(find.text('check-mail:account@example.test:true'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> closeForgetPasswordTestApp({
  required WidgetTester tester,
  required GoRouter router,
  required ForgetPasswordCubit cubit,
}) async {
  router.dispose();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 500));
  await tester.runAsync(cubit.close);
}
