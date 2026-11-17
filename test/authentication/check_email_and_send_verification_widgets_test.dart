import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/text_form_fields/unique_email_form_field/controller/unique_email_form_field_cubit.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/domain.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/presentation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const toastChannel = MethodChannel('PonnamKarthik/fluttertoast');

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, (call) async => true);
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  setUp(() {
    AppConstants.verifiedEmails.clear();
    AppConstants.verifiedEmailTimes.clear();
  });

  for (final bool isPasswordReset in [false, true]) {
    testWidgets(
      'email form checks address and navigates with the right purpose: $isPasswordReset',
      (tester) async {
        tester.view.physicalSize = const Size(280, 640);
        tester.view.devicePixelRatio = 1;
        tester.view.viewInsets = const FakeViewPadding(bottom: 210);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);

        final pendingCheck = Completer<Either<Failure, bool>>();
        final repository = FakeEmailRepository()..pendingCheck = pendingCheck;
        final emailButtonCubit = createEmailButtonCubit(repository);
        addTearDown(emailButtonCubit.close);
        final router = createEmailFormRouter(
          cubit: emailButtonCubit,
          isPasswordReset: isPasswordReset,
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          buildTestApp(router, brightness: Brightness.dark),
        );
        expect(find.text('Enter a valid email address'), findsOneWidget);
        expect(
          tester
              .getSemantics(find.byType(TextFormField))
              .getSemanticsData()
              .flagsCollection
              .isTextField,
          isTrue,
        );

        await tester.enterText(
          find.byType(TextFormField),
          isPasswordReset ? 'person@example.test' : 'new@example.test',
        );
        await tester.pumpAndSettle();
        expect(find.text('Send verification code'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Send verification code'));
        await tester.pump();
        expect(find.text('Checking email…'), findsOneWidget);
        expect(
          tester
              .widget<ElevatedButton>(
                find.widgetWithText(ElevatedButton, 'Checking email…'),
              )
              .onPressed,
          isNull,
        );
        expect(repository.checkCalls, 1);
        await emailButtonCubit.verifyEmail(
          isEmailShouldBeExists: isPasswordReset,
        );
        expect(repository.checkCalls, 1);
        pendingCheck.complete(Right(isPasswordReset));
        await tester.pumpAndSettle();

        final expectedEmail = isPasswordReset
            ? 'person@example.test'
            : 'new@example.test';
        expect(
          find.text('verification:$expectedEmail:$isPasswordReset'),
          findsOneWidget,
        );
        expect(repository.checkedEmails, [expectedEmail]);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'an existence-check failure blocks navigation and permits retry',
    (tester) async {
      final repository = FakeEmailRepository()
        ..checkResult = const Left(UnknownFailure(message: 'offline'));
      final emailButtonCubit = createEmailButtonCubit(repository);
      addTearDown(emailButtonCubit.close);
      final router = createEmailFormRouter(
        cubit: emailButtonCubit,
        isPasswordReset: false,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(buildTestApp(router));
      await tester.enterText(find.byType(TextFormField), 'new@example.test');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send verification code'));
      await tester.pumpAndSettle();

      expect(repository.checkCalls, 1);
      expect(find.text('verification:new@example.test:false'), findsNothing);
      expect(find.text('Send verification code'), findsOneWidget);

      repository.checkResult = const Right(false);
      await tester.tap(find.text('Send verification code'));
      await tester.pumpAndSettle();

      expect(repository.checkCalls, 2);
      expect(find.text('verification:new@example.test:false'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('closing the email Cubit cancels and discards a pending query', (
    tester,
  ) async {
    final pendingCheck = Completer<Either<Failure, bool>>();
    final repository = FakeEmailRepository()..pendingCheck = pendingCheck;
    final emailButtonCubit = createEmailButtonCubit(repository);
    final router = createEmailFormRouter(
      cubit: emailButtonCubit,
      isPasswordReset: false,
    );

    await tester.pumpWidget(buildTestApp(router));
    await tester.enterText(find.byType(TextFormField), 'new@example.test');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send verification code'));
    await tester.pump();

    final cancelToken =
        emailButtonCubit.uniqueEmailFormFieldCubit.checkEmailExistenceCancelToken!;
    router.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(emailButtonCubit.close);
    expect(cancelToken.isCancelled, isTrue);

    pendingCheck.complete(const Right(false));
    await tester.pump();

    expect(find.text('verification:new@example.test:false'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final bool isPasswordReset in [false, true]) {
    testWidgets(
      'a valid verification code routes to the intended next step: $isPasswordReset',
      (tester) async {
        tester.view.physicalSize = const Size(280, 640);
        tester.view.devicePixelRatio = 1;
        tester.view.viewInsets = const FakeViewPadding(bottom: 190);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);

        final repository = FakeEmailRepository();
        final cubit = CheckMailCubit(
          sendEmailVerificationUseCase: SendEmailVerificationUseCase(
            repoAbstraction: repository,
          ),
        );
        addTearDown(cubit.close);

        final parameters = EmailParametersModel(
          email: 'person@example.test',
          isComingFromForgetPasswordScreen: isPasswordReset,
        );
        final router = createVerificationRouter(cubit, parameters);
        addTearDown(router.dispose);

        await tester.pumpWidget(
          buildTestApp(router, brightness: Brightness.dark),
        );
        await cubit.sendMessage(email: 'person@example.test');
        cubit.verificationTimerHandler.dispose();
        await tester.pumpAndSettle();
        expect(find.text('Verify your email'), findsOneWidget);
        expect(tester.takeException(), isNull);

        cubit.handleCodeComplete('123456');
        await tester.pump();
        expect(find.widgetWithText(ElevatedButton, 'Continue'), findsOneWidget);
        await tester.ensureVisible(find.text('Continue'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        final target = isPasswordReset ? 'reset:' : 'signup:';
        expect(find.text('$target${parameters.email}'), findsOneWidget);
        expect(AppConstants.verifiedEmails, contains(parameters.email));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 5));
      },
    );
  }

  for (final bool isPasswordReset in [false, true]) {
    testWidgets(
      'a previously verified email skips code verification: $isPasswordReset',
      (tester) async {
        const email = 'person@example.test';
        AppConstants.verifiedEmails.add(email);
        final repository = FakeEmailRepository();
        final emailButtonCubit = createEmailButtonCubit(repository);
        addTearDown(emailButtonCubit.close);
        final router = createEmailFormRouter(
          cubit: emailButtonCubit,
          isPasswordReset: isPasswordReset,
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(buildTestApp(router));
        await tester.enterText(find.byType(TextFormField), email);
        await tester.pumpAndSettle();
        expect(find.text('Continue'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(repository.checkCalls, 0);
        expect(repository.sentEmails, isEmpty);
        expect(
          find.text('${isPasswordReset ? 'reset:' : 'signup:'}$email'),
          findsOneWidget,
        );
      },
    );
  }
}

UniqueEmailFormFieldWithVerificationButtonCubit createEmailButtonCubit(
  FakeEmailRepository repository,
) {
  final emailFieldCubit = UniqueEmailFormFieldCubit(
    checkEmailExistenceUseCase: CheckEmailExistenceUseCase(
      repoAbstraction: repository,
    ),
  );
  return UniqueEmailFormFieldWithVerificationButtonCubit(
    uniqueEmailFormFieldCubit: emailFieldCubit,
  );
}

GoRouter createEmailFormRouter({
  required UniqueEmailFormFieldWithVerificationButtonCubit cubit,
  required bool isPasswordReset,
}) => GoRouter(
  initialLocation: '/email',
  routes: [
    GoRoute(
      path: '/email',
      builder: (context, state) => Scaffold(
        body: SingleChildScrollView(
          child: UniqueEmailFormFieldWithVerificationButton(
            cubit: cubit,
            isEmailMustBeExists: isPasswordReset,
            isStartLoadingPage: false,
          ),
        ),
      ),
    ),
    GoRoute(
      path: Routes.checkMailScreen,
      builder: (context, state) {
        final parameters = state.extra! as EmailParametersModel;
        return Scaffold(
          body: Text(
            'verification:${parameters.email}:${parameters.isComingFromForgetPasswordScreen}',
          ),
        );
      },
    ),
    GoRoute(
      path: Routes.resetPasswordScreen,
      builder: (context, state) => Scaffold(body: Text('reset:${state.extra}')),
    ),
    GoRoute(
      path: Routes.createAccountScreen,
      builder: (context, state) =>
          Scaffold(body: Text('signup:${state.extra}')),
    ),
  ],
);

GoRouter createVerificationRouter(
  CheckMailCubit cubit,
  EmailParametersModel parameters,
) => GoRouter(
  initialLocation: Routes.checkMailScreen,
  routes: [
    GoRoute(
      path: Routes.checkMailScreen,
      builder: (context, state) => BlocProvider.value(
        value: cubit,
        child: CheckMailScreen(emailParametersModel: parameters),
      ),
    ),
    GoRoute(
      path: Routes.resetPasswordScreen,
      builder: (context, state) => Scaffold(body: Text('reset:${state.extra}')),
    ),
    GoRoute(
      path: Routes.createAccountScreen,
      builder: (context, state) =>
          Scaffold(body: Text('signup:${state.extra}')),
    ),
  ],
);

Widget buildTestApp(
  GoRouter router, {
  Brightness brightness = Brightness.light,
}) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, child) => MaterialApp.router(
    routerConfig: router,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff4b7555),
        brightness: brightness,
      ),
      useMaterial3: true,
    ),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);

class FakeEmailRepository
    implements EmailCheckAndSendVerificationRepositoryAbstraction {
  Either<Failure, bool> checkResult = const Right(false);
  Either<Failure, String> sendResult = const Right('123456');
  Completer<Either<Failure, bool>>? pendingCheck;
  final checkedEmails = <String>[];
  final sentEmails = <String>[];
  int checkCalls = 0;

  @override
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) {
    checkedEmails.add(email);
    checkCalls++;
    return pendingCheck?.future ?? Future.value(checkResult);
  }

  @override
  Future<Either<Failure, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) {
    sentEmails.add(email);
    return Future.value(sendResult);
  }

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async => const Right(unit);
}
