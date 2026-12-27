import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/features/authentication_test/screen/authentication_test_screen.dart';

void main() {
  testWidgets('delegates logout from the authenticated result screen', (
    WidgetTester tester,
  ) async {
    int logoutCallCount = 0;
    const AuthenticationUserEntity user = AuthenticationUserEntity(
      id: 'test-user',
      email: 'person@example.test',
      emailConfirmedAt: '2026-01-01T00:00:00Z',
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (BuildContext context, Widget? child) => MaterialApp(
          home: AuthenticationTestScreen(
            user: user,
            onLogout: () async {
              logoutCallCount++;
            },
          ),
        ),
      ),
    );

    expect(find.text('Authentication succeeded'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pump();

    expect(logoutCallCount, 1);
  });

  testWidgets('keeps logout available when guest data is absent', (
    WidgetTester tester,
  ) async {
    int logoutCallCount = 0;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (BuildContext context, Widget? child) => MaterialApp(
          home: AuthenticationTestScreen(
            user: null,
            onLogout: () async {
              logoutCallCount++;
            },
          ),
        ),
      ),
    );

    expect(
      find.text('No user data was passed to this screen.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Log out'));
    await tester.pump();

    expect(logoutCallCount, 1);
  });
}
