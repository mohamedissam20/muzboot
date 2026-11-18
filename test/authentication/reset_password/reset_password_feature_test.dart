import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/reset_password/domain/use_cases/send_reset_password_email_use_case.dart';
import 'package:shopping/user/features/authentication/reset_password/presentation/controller/reset_password_cubit.dart';
import 'package:shopping/user/features/authentication/reset_password/presentation/controller/reset_password_states.dart';
import 'package:shopping/user/features/authentication/reset_password/presentation/screen/reset_password_screen.dart';

import 'reset_password_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('success state only follows a successful send', () async {
    final FakeResetPasswordRepository repository = FakeResetPasswordRepository()
      ..results.add(const Right(unit));
    final ResetPasswordCubit cubit = createResetPasswordCubit(repository);
    addTearDown(cubit.close);

    await cubit.sendResetPasswordMessage(email: 'person@example.test');

    expect(cubit.state.startLoading, isFalse);
    expect(cubit.state.emailSent, isTrue);
    expect(cubit.state.errorMessage, isNull);
    expect(repository.sentEmails, <String>['person@example.test']);
    expect(repository.cancelTokens.single.isCancelled, isTrue);
  });

  test('failure ends loading and exposes the mapped error message', () async {
    final NoInternetConnectionFailure failure = NoInternetConnectionFailure(
      rawError: StateError('offline'),
      stackTrace: StackTrace.current,
    );
    final FakeResetPasswordRepository repository = FakeResetPasswordRepository()
      ..results.add(Left(failure));
    final ResetPasswordCubit cubit = createResetPasswordCubit(repository);
    addTearDown(cubit.close);

    await cubit.sendResetPasswordMessage(email: 'person@example.test');

    expect(cubit.state.startLoading, isFalse);
    expect(cubit.state.emailSent, isFalse);
    expect(cubit.state.errorMessage, failure.message);
    expect(repository.cancelTokens.single.isCancelled, isTrue);
  });

  test('ignores duplicate calls while one send is pending', () async {
    final Completer<Either<Failure, Unit>> pendingResult =
        Completer<Either<Failure, Unit>>();
    final FakeResetPasswordRepository repository = FakeResetPasswordRepository()
      ..pendingResult = pendingResult;
    final ResetPasswordCubit cubit = createResetPasswordCubit(repository);
    addTearDown(cubit.close);

    final Future<void> firstRequest = cubit.sendResetPasswordMessage(
      email: 'person@example.test',
    );
    final Future<void> duplicateRequest = cubit.sendResetPasswordMessage(
      email: 'person@example.test',
    );
    await duplicateRequest;

    expect(repository.sentEmails, <String>['person@example.test']);
    expect(repository.cancelTokens, hasLength(1));

    pendingResult.complete(const Right(unit));
    await firstRequest;

    expect(cubit.state.emailSent, isTrue);
    expect(repository.cancelTokens.single.isCancelled, isTrue);
  });

  test(
    'closing the Cubit cancels a request and discards its late result',
    () async {
      final Completer<Either<Failure, Unit>> pendingResult =
          Completer<Either<Failure, Unit>>();
      final FakeResetPasswordRepository repository =
          FakeResetPasswordRepository()..pendingResult = pendingResult;
      final ResetPasswordCubit cubit = createResetPasswordCubit(repository);

      final Future<void> request = cubit.sendResetPasswordMessage(
        email: 'person@example.test',
      );
      final CancelToken cancelToken = repository.cancelTokens.single;

      await cubit.close();
      expect(cancelToken.isCancelled, isTrue);

      pendingResult.complete(const Right(unit));
      await request;

      expect(cubit.state.startLoading, isTrue);
      expect(cubit.state.emailSent, isFalse);
      expect(cubit.state.errorMessage, isNull);
    },
  );

  for (final Brightness brightness in <Brightness>[
    Brightness.light,
    Brightness.dark,
  ]) {
    testWidgets('renders success accessibly on a narrow $brightness screen', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final SemanticsHandle semantics = tester.ensureSemantics();

      final FakeResetPasswordRepository repository =
          FakeResetPasswordRepository()..results.add(const Right(unit));
      final ResetPasswordCubit cubit = createResetPasswordCubit(repository);
      await cubit.sendResetPasswordMessage(email: 'person@example.test');
      addTearDown(cubit.close);

      await tester.pumpWidget(
        buildResetPasswordTestApp(
          home: BlocProvider<ResetPasswordCubit>.value(
            value: cubit,
            child: const ResetPasswordScreen(email: 'person@example.test'),
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Check your email'), findsOneWidget);
      expect(
        find.text(
          'We sent password reset instructions to person@example.test.',
        ),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(ElevatedButton, 'Back to sign in'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Back to sign in'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    });
  }

  testWidgets('shows an offline failure and retries successfully', (
    WidgetTester tester,
  ) async {
    final NoInternetConnectionFailure offlineFailure =
        NoInternetConnectionFailure(
          rawError: StateError('offline'),
          stackTrace: StackTrace.current,
        );
    final FakeResetPasswordRepository repository = FakeResetPasswordRepository()
      ..results.add(Left(offlineFailure))
      ..results.add(const Right(unit));
    final ResetPasswordCubit cubit = createResetPasswordCubit(repository);
    await cubit.sendResetPasswordMessage(email: 'person@example.test');
    addTearDown(cubit.close);

    await tester.pumpWidget(
      buildResetPasswordTestApp(
        home: BlocProvider<ResetPasswordCubit>.value(
          value: cubit,
          child: const ResetPasswordScreen(email: 'person@example.test'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(offlineFailure.message), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Check your email'), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(repository.sentEmails, <String>[
      'person@example.test',
      'person@example.test',
    ]);
    expect(repository.cancelTokens, hasLength(2));
    expect(repository.cancelTokens[0], isNot(same(repository.cancelTokens[1])));
    expect(
      repository.cancelTokens.every((CancelToken token) => token.isCancelled),
      isTrue,
    );
    expect(find.text('Check your email'), findsOneWidget);
    expect(find.text(offlineFailure.message), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'back navigation remains usable during loading and cancels send',
    (WidgetTester tester) async {
      final Completer<Either<Failure, Unit>> pendingResult =
          Completer<Either<Failure, Unit>>();
      final FakeResetPasswordRepository repository =
          FakeResetPasswordRepository()..pendingResult = pendingResult;
      final ResetPasswordCubit cubit = createResetPasswordCubit(repository);
      final GoRouter router = createResetPasswordRouter(cubit);
      addTearDown(router.dispose);

      await tester.pumpWidget(buildResetPasswordTestApp(router: router));
      await tester.pump();

      expect(find.text('Please wait…'), findsOneWidget);
      expect(find.text('Sending password reset email'), findsOneWidget);
      expect(find.text('Check your email'), findsNothing);
      final CancelToken cancelToken = repository.cancelTokens.single;

      await tester.tap(find.text('Back to sign in'));
      await tester.pumpAndSettle();

      expect(find.text('sign-in-page'), findsOneWidget);
      expect(cancelToken.isCancelled, isTrue);

      pendingResult.complete(const Right(unit));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}

ResetPasswordCubit createResetPasswordCubit(
  FakeResetPasswordRepository repository,
) {
  return ResetPasswordCubit(
    sendResetPasswordEmailUseCase: SendResetPasswordEmailUseCase(
      resetPasswordRepositoryAbstraction: repository,
    ),
  );
}

Widget buildResetPasswordTestApp({
  Widget? home,
  GoRouter? router,
  Brightness brightness = Brightness.light,
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (BuildContext context, Widget? screenUtilChild) {
      final ThemeData themeData = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff4b7555),
          brightness: brightness,
        ),
        useMaterial3: true,
      );
      if (router != null) {
        return MaterialApp.router(
          routerConfig: router,
          theme: themeData,
          builder: buildResetPasswordMediaQuery,
        );
      }

      return MaterialApp(
        home: home,
        theme: themeData,
        builder: buildResetPasswordMediaQuery,
      );
    },
  );
}

Widget buildResetPasswordMediaQuery(BuildContext context, Widget? child) {
  return MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child ?? const SizedBox.shrink(),
  );
}

GoRouter createResetPasswordRouter(ResetPasswordCubit cubit) {
  return GoRouter(
    initialLocation: Routes.resetPasswordScreen,
    routes: <RouteBase>[
      GoRoute(
        path: Routes.resetPasswordScreen,
        builder: (BuildContext context, GoRouterState state) =>
            BlocProvider<ResetPasswordCubit>(
              create: (BuildContext context) =>
                  cubit..sendResetPasswordMessage(email: 'person@example.test'),
              child: const ResetPasswordScreen(email: 'person@example.test'),
            ),
      ),
      GoRoute(
        path: Routes.registerScreen,
        builder: (BuildContext context, GoRouterState state) =>
            const Scaffold(body: Text('sign-in-page')),
      ),
    ],
  );
}
