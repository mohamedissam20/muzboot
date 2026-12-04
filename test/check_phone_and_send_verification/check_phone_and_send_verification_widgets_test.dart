import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';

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

  testWidgets(
    'phone verification stays readable in a narrow dark view with keyboard inset',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(280, 640);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      final CheckPhoneCubit cubit = createPhoneCubit();
      addTearDown(cubit.close);
      final GoRouter router = createPhoneRouter(cubit);
      addTearDown(router.dispose);

      await tester.pumpWidget(buildTestApp(router, Brightness.dark));
      await tester.tap(find.text('Open phone verification'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      cubit.emit(
        cubit.state.copyWith(
          startLoading: false,
          seconds: 30,
          errorMessage: 'Network unavailable',
        ),
      );
      await tester.pump();

      expect(find.text('Verify your phone'), findsOneWidget);
      expect(
        find.text('Enter the 6-digit code sent to +201069784231.'),
        findsOneWidget,
      );
      expect(find.text('Network unavailable'), findsOneWidget);
      expect(find.text('Resend in 00:30'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(6));
      expect(
        tester
            .getSemantics(find.byType(TextFormField).first)
            .getSemanticsData()
            .flagsCollection
            .isTextField,
        isTrue,
      );
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, 'Resend in 00:30'),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('an invalid code shows an inline error and keeps the page open', (
    WidgetTester tester,
  ) async {
    final CheckPhoneCubit cubit = createPhoneCubit();
    addTearDown(cubit.close);
    final GoRouter router = createPhoneRouter(cubit);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildTestApp(router));
    await tester.tap(find.text('Open phone verification'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    cubit.emit(cubit.state.copyWith(startLoading: false));
    cubit.verificationCodeChallenge.issue('123456');
    cubit.handleCodeComplete('000000');
    await tester.pump();
    await tester.ensureVisible(find.text('Continue'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Invalid or expired code'), findsOneWidget);
    expect(find.text('Verify your phone'), findsOneWidget);
    expect(find.text('Entry screen'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a valid phone code returns success to the previous route', (
    WidgetTester tester,
  ) async {
    final CheckPhoneCubit cubit = createPhoneCubit();
    addTearDown(cubit.close);
    final GoRouter router = createPhoneRouter(cubit);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildTestApp(router));
    await tester.tap(find.text('Open phone verification'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    cubit.emit(cubit.state.copyWith(startLoading: false));
    cubit.verificationCodeChallenge.issue('123456');
    cubit.handleCodeComplete('123456');
    await tester.pump();
    await tester.ensureVisible(find.text('Continue'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Entry screen'), findsOneWidget);
    expect(find.text('Verify your phone'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

CheckPhoneCubit createPhoneCubit() => CheckPhoneCubit(
  sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
    repoAbstraction: PhoneVerificationRepositoryFake(),
  ),
);

GoRouter createPhoneRouter(CheckPhoneCubit cubit) => GoRouter(
  initialLocation: '/entry',
  routes: [
    GoRoute(
      path: '/entry',
      builder: (BuildContext context, GoRouterState state) => Scaffold(
        body: Column(
          children: [
            const Text('Entry screen'),
            TextButton(
              onPressed: () => context.push('/verify'),
              child: const Text('Open phone verification'),
            ),
          ],
        ),
      ),
    ),
    GoRoute(
      path: '/verify',
      builder: (BuildContext context, GoRouterState state) =>
          BlocProvider.value(
            value: cubit,
            child: const CheckPhoneScreen(phone: '+201069784231'),
          ),
    ),
  ],
);

Widget buildTestApp(
  GoRouter router, [
  Brightness brightness = Brightness.light,
]) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (BuildContext context, Widget? child) => MaterialApp.router(
    routerConfig: router,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff4b7555),
        brightness: brightness,
      ),
      useMaterial3: true,
    ),
    builder: (BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);

class PhoneVerificationRepositoryFake
    implements PhoneCheckAndSendVerificationRepositoryAbstraction {
  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => const Right(false);

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => const Right('123456');
}
