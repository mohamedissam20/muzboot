import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import 'register_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel toastChannel = MethodChannel(
    'PonnamKarthik/fluttertoast',
  );

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, (_) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  testWidgets('clears the signed-in session and emits guest navigation', (
    tester,
  ) async {
    await _initializeScreenUtil(tester);
    final fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    AppConstants.accessToken = 'old-access-token';
    AppConstants.refreshToken = 'old-refresh-token';

    await fixture.cubit.continueAsGuest();

    expect(fixture.rememberMeRepository.calls, [
      (rememberMe: false, refreshToken: ''),
    ]);
    expect(AppConstants.accessToken, isNull);
    expect(AppConstants.refreshToken, isNull);
    expect(fixture.cubit.state, isA<NavigateToGuestHomeScreen>());
    expect(fixture.cubit.state.startLoading, isTrue);
  });

  testWidgets('does not navigate if the signed-in marker cannot be cleared', (
    tester,
  ) async {
    await _initializeScreenUtil(tester);
    final fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    fixture.rememberMeRepository.persistCall =
        ({required rememberMe, required refreshToken}) async =>
            RememberMePersistenceEntity(
              refreshTokenStored: false,
              sessionFlagStored: false,
              failures: const [],
            );

    await fixture.cubit.continueAsGuest();

    expect(fixture.cubit.state, isA<RegisterStates>());
    expect(fixture.cubit.state, isNot(isA<NavigateToGuestHomeScreen>()));
    expect(fixture.cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'stops after the screen closes while clearing guest persistence',
    (tester) async {
      await _initializeScreenUtil(tester);
      final fixture = RegisterTestFixture();
      final completer = Completer<RememberMePersistenceEntity>();
      fixture.rememberMeRepository.persistCall =
          ({required rememberMe, required refreshToken}) => completer.future;

      final continueAsGuest = fixture.cubit.continueAsGuest();
      await tester.pump();
      final close = fixture.cubit.close();
      await tester.pump();
      completer.complete(
        RememberMePersistenceEntity(
          refreshTokenStored: false,
          sessionFlagStored: true,
          failures: const [],
        ),
      );
      await continueAsGuest;
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await close;

      expect(fixture.cubit.state, isNot(isA<NavigateToGuestHomeScreen>()));
      expect(fixture.appCubit.state.firstName, isNull);
    },
  );

  testWidgets('ignores a repeated guest action while storage is pending', (
    tester,
  ) async {
    await _initializeScreenUtil(tester);
    final fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    final completer = Completer<RememberMePersistenceEntity>();
    fixture.rememberMeRepository.persistCall =
        ({required rememberMe, required refreshToken}) => completer.future;

    final first = fixture.cubit.continueAsGuest();
    await fixture.cubit.continueAsGuest();

    expect(fixture.rememberMeRepository.calls, hasLength(1));
    completer.complete(
      RememberMePersistenceEntity(
        refreshTokenStored: false,
        sessionFlagStored: true,
        failures: const [],
      ),
    );
    await first;
    expect(fixture.cubit.state, isA<NavigateToGuestHomeScreen>());
  });
}

Future<void> _initializeScreenUtil(WidgetTester tester) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, child) =>
          const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
    ),
  );
}
