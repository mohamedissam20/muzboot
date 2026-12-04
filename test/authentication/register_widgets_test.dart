import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/continue_as_guest_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/login_and_signup_tap_bar.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/register_screen.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/signup_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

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

  testWidgets('routes a completed sign-in through the listener state', (
    tester,
  ) async {
    final RegisterTestFixture fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    });

    final String previousLocation = Routes.nextInitialLocation;
    final Object? previousExtra = Routes.nextInitialExtra;
    final int previousSession = Routes.session.value;
    final String? previousFromPath = navTracker.fromPath;
    final String? previousToPath = navTracker.toPath;
    addTearDown(() {
      Routes.nextInitialLocation = previousLocation;
      Routes.nextInitialExtra = previousExtra;
      Routes.session.value = previousSession;
      navTracker.fromPath = previousFromPath;
      navTracker.toPath = previousToPath;
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: BlocProvider.value(
              value: fixture.cubit,
              child: const RegisterScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    const UserDataEntity userData = UserDataEntity(
      userEntity: UserEntity(
        firstname: 'Test',
        lastname: 'User',
        phone: '',
        email: 'test@example.test',
        lat: null,
        lng: null,
        id: 'test-user-id',
        writtenLocation: '',
        image: null,
        pin: null,
        countryKey: '+20',
        countryCode: 'EG',
      ),
      likes: [],
    );
    fixture.cubit.emit(
      NavigateToHomeScreen(
        previousState: fixture.cubit.state,
        userDataEntity: userData,
      ),
    );
    await tester.pump();

    expect(Routes.nextInitialLocation, Routes.homeScreen);
    expect(Routes.nextInitialExtra, same(userData));
    expect(Routes.session.value, previousSession + 1);
    expect(navTracker.fromPath, Routes.registerScreen);
    expect(navTracker.toPath, Routes.homeScreen);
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
