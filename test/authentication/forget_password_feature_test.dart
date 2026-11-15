import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/routes.dart';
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

      expect(
        router.routeInformationProvider.value.uri.path,
        '/forget-password-test',
      );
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

      expect(
        router.routeInformationProvider.value.uri.path,
        Routes.resetPasswordScreen,
      );
      expect(find.text('reset:$email'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      await cubit.close();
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
    expect(
      router.routeInformationProvider.value.uri.path,
      Routes.checkMailScreen,
    );
    expect(find.text('check-mail:account@example.test:true'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await cubit.close();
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

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await cubit.close();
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
    expect(
      router.routeInformationProvider.value.uri.path,
      '/forget-password-test',
    );
    expect(find.text('Send verification code'), findsOneWidget);

    repository.checkResult = const Right(true);
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();

    expect(repository.checkCalls, 2);
    expect(
      router.routeInformationProvider.value.uri.path,
      Routes.checkMailScreen,
    );
    expect(find.text('check-mail:account@example.test:true'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await cubit.close();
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

      final CancelToken requestToken =
          cubit.emailCubit.emailFormFieldCubit.checkEmailExistenceCancelToken!;
      expect(find.text('Checking email…'), findsOneWidget);
      expect(repository.checkCalls, 1);

      await tester.tap(find.text('Checking email…'));
      await tester.pump();
      expect(repository.checkCalls, 1);

      await cubit.close();
      expect(requestToken.isCancelled, isTrue);
      expect(cubit.emailCubit.isClosed, isTrue);
      expect(cubit.emailCubit.emailFormFieldCubit.isClosed, isTrue);

      pendingCheck.complete(const Right(true));
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/forget-password-test',
      );
      expect(find.text('check-mail:account@example.test:true'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    },
  );
}
