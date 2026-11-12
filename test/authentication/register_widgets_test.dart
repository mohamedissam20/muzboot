import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/continue_as_guest_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/login_and_signup_tap_bar.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/signup_button.dart';

import 'register_test_fixture.dart';

void main() {
  testWidgets('switches tabs and blocks changes while loading', (tester) async {
    final RegisterTestFixture fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    await pumpRegisterControls(tester, fixture);

    expect(fixture.cubit.state.selectedIndex, 0);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(fixture.cubit.state.selectedIndex, 1);

    fixture.cubit.emit(fixture.cubit.state.copyWith(startLoading: true));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(fixture.cubit.state.selectedIndex, 1);

    await tester.tap(find.text('Continue as guest'));
    await tester.pump();
    expect(fixture.repository.calls, isEmpty);
  });

  testWidgets('remains within a narrow dark-mode viewport', (tester) async {
    tester.view.physicalSize = const Size(280, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final RegisterTestFixture fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    await pumpRegisterControls(tester, fixture, brightness: Brightness.dark);

    expect(tester.takeException(), isNull);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
  });

  testWidgets('renders controls in light mode', (tester) async {
    final RegisterTestFixture fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    await pumpRegisterControls(tester, fixture, brightness: Brightness.light);

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
  });

  testWidgets(
    'enables the create-account verification control for a valid email without sending',
    (tester) async {
      final RegisterTestFixture fixture = RegisterTestFixture();
      addTearDown(fixture.close);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) => MaterialApp(
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xff4b7555),
              ),
              useMaterial3: true,
            ),
            home: Scaffold(
              body: BlocProvider.value(
                value: fixture.cubit,
                child: const SignupFieldAndButton(),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Enter a valid email address'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'person@example.test');
      await tester.pumpAndSettle();

      expect(find.text('Send verification code'), findsOneWidget);
      expect(fixture.repository.calls, isEmpty);
    },
  );
}

Future<void> pumpRegisterControls(
  WidgetTester tester,
  RegisterTestFixture fixture, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, child) => MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff4b7555),
            brightness: brightness,
          ),
          useMaterial3: true,
        ),
        home: Scaffold(
          body: BlocProvider.value(
            value: fixture.cubit,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [LoginAndSignupTapBar(), ContinueAsGuestButton()],
            ),
          ),
        ),
      ),
    ),
  );
}
