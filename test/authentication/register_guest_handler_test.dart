import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';

import 'register_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel toastChannel = MethodChannel(
    'PonnamKarthik/fluttertoast',
  );

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, (ignoredValue) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  testWidgets('clears the signed-in session and reports guest readiness', (
    tester,
  ) async {
    await initializeScreenUtil(tester);
    final fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    AppConstants.accessToken = 'old-access-token';
    AppConstants.refreshToken = 'old-refresh-token';

    final bool isReady = await fixture.cubit.continueAsGuest();

    expect(fixture.rememberMeRepository.calls, [
      (rememberMe: false, refreshToken: ''),
    ]);
    expect(AppConstants.accessToken, isNull);
    expect(AppConstants.refreshToken, isNull);
    expect(isReady, isTrue);
    expect(fixture.cubit.state.startLoading, isFalse);
  });

  testWidgets('does not navigate if the signed-in marker cannot be cleared', (
    tester,
  ) async {
    await initializeScreenUtil(tester);
    final fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    fixture.rememberMeRepository.persistCall =
        ({required rememberMe, required refreshToken}) async =>
            RememberMePersistenceEntity(
              refreshTokenStored: false,
              sessionFlagStored: false,
              failures: const [],
            );

    final bool isReady = await fixture.cubit.continueAsGuest();

    expect(isReady, isFalse);
    expect(fixture.cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'stops after the screen closes while clearing guest persistence',
    (tester) async {
      await initializeScreenUtil(tester);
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
      final bool isReady = await continueAsGuest;
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await close;

      expect(isReady, isFalse);
      expect(fixture.appCubit.state.firstName, isNull);
    },
  );

  testWidgets('ignores a repeated guest action while storage is pending', (
    tester,
  ) async {
    await initializeScreenUtil(tester);
    final fixture = RegisterTestFixture();
    addTearDown(fixture.close);
    final completer = Completer<RememberMePersistenceEntity>();
    fixture.rememberMeRepository.persistCall =
        ({required rememberMe, required refreshToken}) => completer.future;

    final first = fixture.cubit.continueAsGuest();
    final bool secondResult = await fixture.cubit.continueAsGuest();

    expect(fixture.rememberMeRepository.calls, hasLength(1));
    expect(secondResult, isFalse);
    completer.complete(
      RememberMePersistenceEntity(
        refreshTokenStored: false,
        sessionFlagStored: true,
        failures: const [],
      ),
    );
    expect(await first, isTrue);
    expect(fixture.cubit.state.startLoading, isFalse);
  });
}

Future<void> initializeScreenUtil(WidgetTester tester) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, child) =>
          const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
    ),
  );
}
