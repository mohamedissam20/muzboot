import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/use_cases/set_pin_use_case.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_states.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/screen/payment_pin_screen.dart';

import 'payment_pin_test_fakes.dart';

void main() {
  group('Payment PIN workflow', () {
    test(
      'skip completes without calling the repository or changing the user',
      () async {
        final FakePaymentPinRepository repository = FakePaymentPinRepository();
        final PaymentPinCubit cubit = createPaymentPinCubit(repository);
        final UserDataEntity userData = createPaymentPinUserData();

        await cubit.createUserPinCaller(pin: null, userData: userData);

        expect(cubit.state, isA<PaymentPinSuccessfulState>());
        expect(
          (cubit.state as PaymentPinSuccessfulState).userDataEntity,
          userData,
        );
        expect(repository.pins, isEmpty);
        await cubit.close();
      },
    );

    test(
      'successful save returns updated user data and clears the request token',
      () async {
        final FakePaymentPinRepository repository = FakePaymentPinRepository();
        final PaymentPinCubit cubit = createPaymentPinCubit(repository);
        final UserDataEntity userData = createPaymentPinUserData();
        final String pin = createTestPaymentPin();

        await cubit.createUserPinCaller(pin: pin, userData: userData);

        expect(cubit.state, isA<PaymentPinSuccessfulState>());
        expect(
          (cubit.state as PaymentPinSuccessfulState)
              .userDataEntity
              .userEntity
              .pin,
          pin,
        );
        expect(repository.pins, <String>[pin]);
        expect(repository.cancelTokens.single.isCancelled, isTrue);
        expect(cubit.paymentPinHandler.cancelToken, isNull);
        await cubit.close();
      },
    );

    test(
      'failure remains visible, clears loading, and retry can succeed',
      () async {
        final FakePaymentPinRepository repository = FakePaymentPinRepository()
          ..results.add(
            const Left(UnknownFailure(message: 'Fake connection failure')),
          )
          ..results.add(const Right(unit));
        final PaymentPinCubit cubit = createPaymentPinCubit(repository);
        final UserDataEntity userData = createPaymentPinUserData();
        final String pin = createTestPaymentPin();

        await cubit.createUserPinCaller(pin: pin, userData: userData);

        expect(cubit.state.startLoading, isFalse);
        expect(cubit.state.failure?.message, 'Fake connection failure');
        expect(cubit.state.activeContinueButton, isFalse);

        cubit.onPinCodeChanged(pin);
        await cubit.createUserPinCaller(pin: cubit.pinCode, userData: userData);

        expect(cubit.state, isA<PaymentPinSuccessfulState>());
        expect(repository.pins, <String>[pin, pin]);
        expect(repository.cancelTokens[0].isCancelled, isTrue);
        expect(
          repository.cancelTokens[1],
          isNot(same(repository.cancelTokens[0])),
        );
        await cubit.close();
      },
    );

    test('duplicate submit while a request is pending is ignored', () async {
      final FakePaymentPinRepository repository = FakePaymentPinRepository();
      final Completer<Either<Failure, Unit>> pendingResult =
          Completer<Either<Failure, Unit>>();
      repository.pendingResult = pendingResult;
      final PaymentPinCubit cubit = createPaymentPinCubit(repository);
      final UserDataEntity userData = createPaymentPinUserData();
      final String pin = createTestPaymentPin();

      final Future<void> firstRequest = cubit.createUserPinCaller(
        pin: pin,
        userData: userData,
      );
      await cubit.createUserPinCaller(pin: pin, userData: userData);

      expect(repository.pins, <String>[pin]);
      expect(cubit.state.startLoading, isTrue);

      pendingResult.complete(const Right(unit));
      await firstRequest;

      expect(cubit.state, isA<PaymentPinSuccessfulState>());
      await cubit.close();
    });

    test(
      'closing the Cubit cancels its request and ignores a late result',
      () async {
        final FakePaymentPinRepository repository = FakePaymentPinRepository();
        final Completer<Either<Failure, Unit>> pendingResult =
            Completer<Either<Failure, Unit>>();
        repository.pendingResult = pendingResult;
        final PaymentPinCubit cubit = createPaymentPinCubit(repository);
        final Future<void> pendingRequest = cubit.createUserPinCaller(
          pin: createTestPaymentPin(),
          userData: createPaymentPinUserData(),
        );
        final CancelToken cancelToken = repository.cancelTokens.single;

        await cubit.close();
        expect(cancelToken.isCancelled, isTrue);

        pendingResult.complete(const Right(unit));
        await pendingRequest;

        expect(cubit.state, isA<PaymentPinStates>());
      },
    );
  });

  group('Payment PIN screen', () {
    testWidgets('Skip follows the home route without a remote write', (
      WidgetTester tester,
    ) async {
      final FakePaymentPinRepository repository = FakePaymentPinRepository();
      final PaymentPinCubit cubit = createPaymentPinCubit(repository);
      final GoRouter router = createPaymentPinRouter(
        cubit: cubit,
        userData: createPaymentPinUserData(),
      );
      addTearDown(router.dispose);
      addTearDown(cubit.close);

      await tester.pumpWidget(buildPaymentPinTestApp(router: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('payment-pin-home'), findsOneWidget);
      expect(repository.pins, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows errors and retries on a narrow screen in both themes', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final Brightness brightness in <Brightness>[
        Brightness.light,
        Brightness.dark,
      ]) {
        final FakePaymentPinRepository repository = FakePaymentPinRepository()
          ..results.add(
            const Left(UnknownFailure(message: 'Fake connection failure')),
          )
          ..results.add(const Right(unit));
        final PaymentPinCubit cubit = createPaymentPinCubit(repository);
        final GoRouter router = createPaymentPinRouter(
          cubit: cubit,
          userData: createPaymentPinUserData(),
        );
        final SemanticsHandle semantics = tester.ensureSemantics();

        await tester.pumpWidget(
          buildPaymentPinTestApp(router: router, brightness: brightness),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Six-digit payment PIN'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(6));
        final String pin = createTestPaymentPin();
        for (int index = 0; index < pin.length; index++) {
          await tester.enterText(find.byType(TextField).at(index), pin[index]);
          await tester.pump();
        }

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('Fake connection failure'), findsOneWidget);

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('payment-pin-home'), findsOneWidget);
        expect(repository.pins, <String>[pin, pin]);
        expect(tester.takeException(), isNull);

        semantics.dispose();
        router.dispose();
        await cubit.close();
      }

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

PaymentPinCubit createPaymentPinCubit(FakePaymentPinRepository repository) {
  return PaymentPinCubit(
    setPinUseCase: SetPinUseCase(paymentPinRepositoryAbstraction: repository),
  );
}

Widget buildPaymentPinTestApp({
  required GoRouter router,
  Brightness brightness = Brightness.light,
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (BuildContext context, Widget? child) {
      final ThemeData themeData = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff4b7555),
          brightness: brightness,
        ),
        useMaterial3: true,
      );

      return MaterialApp.router(
        routerConfig: router,
        theme: themeData,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child ?? const SizedBox.shrink(),
        ),
      );
    },
  );
}

GoRouter createPaymentPinRouter({
  required PaymentPinCubit cubit,
  required UserDataEntity userData,
}) {
  return GoRouter(
    initialLocation: Routes.paymentPinScreen,
    routes: <RouteBase>[
      GoRoute(
        path: Routes.paymentPinScreen,
        builder: (BuildContext context, GoRouterState state) =>
            BlocProvider<PaymentPinCubit>.value(
              value: cubit,
              child: PaymentPinScreen(userDataEntity: userData),
            ),
      ),
      GoRoute(
        path: Routes.homeScreen,
        builder: (BuildContext context, GoRouterState state) =>
            const Scaffold(body: Text('payment-pin-home')),
      ),
    ],
  );
}
