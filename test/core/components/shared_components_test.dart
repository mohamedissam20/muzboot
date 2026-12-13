import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/image_carousel.dart';
import 'package:shopping/user/core/components/loading_screen.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/verification_screen_body.dart';
import 'package:shopping/user/core/text_form_fields/notes_or_description_text_field.dart';
import 'package:shopping/user/core/text_form_fields/shake.dart';

void main() {
  group('SharedButton', () {
    testWidgets('runs the action and disables duplicate taps while loading', (
      WidgetTester tester,
    ) async {
      int tapCount = 0;
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: SharedButton(text: 'Save', func: () => tapCount++),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      expect(tapCount, 1);

      await tester.pumpWidget(
        testApp(
          const Scaffold(
            body: SharedButton(
              text: 'Saving',
              func: null,
              isLoading: true,
              loadingLabel: 'Saving item',
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      expect(tapCount, 1);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .semanticsLabel,
        'Saving item',
      );
    });
  });

  group('VerificationCodeFields', () {
    testWidgets('distributes a pasted code and reports completion', (
      WidgetTester tester,
    ) async {
      String changedCode = '';
      String completedCode = '';
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: VerificationCodeFields(
              clearText: false,
              enabled: true,
              fieldMargin: 2,
              fieldWidth: 45,
              fieldHeight: 52,
              onCodeChanged: (String value) => changedCode = value,
              onCodeComplete: (String code) => completedCode = code,
            ),
          ),
        ),
      );

      final Finder fields = find.byType(TextField);
      expect(fields, findsNWidgets(6));
      await tester.enterText(fields.first, '123456');
      await tester.pump();

      final List<TextField> codeFields = tester
          .widgetList<TextField>(fields)
          .toList();
      expect(
        codeFields.map((TextField field) => field.controller!.text).toList(),
        <String>['1', '2', '3', '4', '5', '6'],
      );
      expect(changedCode, '123456');
      expect(completedCode, '123456');
    });

    testWidgets('filters non-digits and clears all fields when requested', (
      WidgetTester tester,
    ) async {
      String changedCode = '';
      String completedCode = '';
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: VerificationCodeFields(
              clearText: false,
              enabled: true,
              fieldMargin: 2,
              fieldWidth: 45,
              fieldHeight: 52,
              onCodeChanged: (String value) => changedCode = value,
              onCodeComplete: (String code) => completedCode = code,
            ),
          ),
        ),
      );

      final Finder fields = find.byType(TextField);
      await tester.enterText(fields.first, '12a345');
      await tester.pump();
      expect(changedCode, '12345');
      expect(completedCode, isEmpty);

      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: VerificationCodeFields(
              clearText: true,
              enabled: true,
              fieldMargin: 2,
              fieldWidth: 45,
              fieldHeight: 52,
              onCodeChanged: (String value) => changedCode = value,
              onCodeComplete: (String code) => completedCode = code,
            ),
          ),
        ),
      );
      await tester.pump();

      final List<TextField> codeFields = tester
          .widgetList<TextField>(fields)
          .toList();
      expect(
        codeFields.map((TextField field) => field.controller!.text).toList(),
        <String>['', '', '', '', '', ''],
      );
    });
  });

  group('LoadingScreen', () {
    testWidgets('blocks interaction and announces the busy state', (
      WidgetTester tester,
    ) async {
      int tapCount = 0;
      await tester.pumpWidget(
        testApp(
          LoadingScreen(
            startLoading: true,
            loadingMessage: 'Saving cart',
            child: Scaffold(
              body: ElevatedButton(
                onPressed: () => tapCount++,
                child: const Text('Save'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Saving cart'), findsOneWidget);
      await tester.tap(find.text('Save'), warnIfMissed: false);
      expect(tapCount, 0);
    });
  });

  group('AfterLoadingCustomWidget', () {
    testWidgets('renders loading, failure retry, and loaded content states', (
      WidgetTester tester,
    ) async {
      int refreshCount = 0;
      await tester.pumpWidget(
        testApp(
          BlocProvider<SampleCubit>(
            create: (BuildContext context) => SampleCubit(SampleState.loading),
            child: AfterLoadingCustomWidget<SampleCubit, SampleState>(
              isLoading: (SampleState state) => state == SampleState.loading,
              failureMessage: (SampleState state) =>
                  state == SampleState.failure ? 'Offline' : null,
              refreshFunction: () => refreshCount++,
              builder: (BuildContext context, SampleState state) =>
                  const Text('Loaded items'),
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final SampleCubit cubit = tester
          .element(
            find.byType(AfterLoadingCustomWidget<SampleCubit, SampleState>),
          )
          .read<SampleCubit>();
      cubit.emit(SampleState.failure);
      await tester.pump();
      expect(find.text('Offline'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(refreshCount, 1);

      cubit.emit(SampleState.loaded);
      await tester.pump();
      expect(find.text('Loaded items'), findsOneWidget);
    });
  });

  group('BackScreen', () {
    testWidgets('runs a custom back action and respects its loading guard', (
      WidgetTester tester,
    ) async {
      final GlobalKey<BackScreenState> screenKey = GlobalKey<BackScreenState>();
      int backCount = 0;
      await tester.pumpWidget(
        testApp(
          BackScreen(
            key: screenKey,
            showBackDialog: false,
            blockBackWhileLoading: true,
            specialBackFunction: () => backCount++,
            child: const Scaffold(body: Text('Details')),
          ),
        ),
      );

      await screenKey.currentState!.handleBackAttempt(false);
      expect(backCount, 0);

      await tester.pumpWidget(
        testApp(
          BackScreen(
            key: screenKey,
            showBackDialog: false,
            blockBackWhileLoading: false,
            specialBackFunction: () => backCount++,
            child: const Scaffold(body: Text('Details')),
          ),
        ),
      );
      await screenKey.currentState!.handleBackAttempt(false);
      expect(backCount, 1);
    });

    testWidgets('only runs a confirmed back action after the user agrees', (
      WidgetTester tester,
    ) async {
      final GlobalKey<BackScreenState> screenKey = GlobalKey<BackScreenState>();
      int backCount = 0;
      await tester.pumpWidget(
        testApp(
          BackScreen(
            key: screenKey,
            showBackDialog: true,
            blockBackWhileLoading: false,
            specialBackFunction: () => backCount++,
            child: const Scaffold(body: Text('Details')),
          ),
        ),
      );

      unawaited(screenKey.currentState!.handleBackAttempt(false));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to go back?'), findsOneWidget);
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(backCount, 0);

      unawaited(screenKey.currentState!.handleBackAttempt(false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(backCount, 1);
    });
  });

  group('ImageCarousel', () {
    testWidgets('shows a theme-aware empty state when there are no images', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const Scaffold(
            body: ImageCarousel(images: <String>[], dimension: 180),
          ),
        ),
      );

      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
      expect(tester.getSize(find.byType(ImageCarousel)), const Size(180, 180));
    });
  });

  group('NotesOrDescriptionTextField', () {
    testWidgets('keeps the supplied controller and applies its enabled state', (
      WidgetTester tester,
    ) async {
      final TextEditingController controller = TextEditingController();
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: NotesOrDescriptionTextField(
              controller: controller,
              enable: true,
              label: 'Add a note',
            ),
          ),
        ),
      );

      final TextField field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller, same(controller));
      expect(field.maxLines, 3);
      expect(field.enabled, isTrue);
      await tester.enterText(find.byType(TextField), 'Delivery note');
      expect(controller.text, 'Delivery note');

      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: NotesOrDescriptionTextField(
              controller: controller,
              enable: false,
              label: 'Add a note',
            ),
          ),
        ),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      controller.dispose();
    });
  });

  group('ShakeWidget', () {
    testWidgets('starts on initial true and stops updating after disposal', (
      WidgetTester tester,
    ) async {
      final GlobalKey<ShakeWidgetState> shakeKey =
          GlobalKey<ShakeWidgetState>();
      await tester.pumpWidget(
        testApp(
          ShakeWidget(
            key: shakeKey,
            shake: true,
            duration: const Duration(milliseconds: 120),
            child: const Text('Invalid field'),
          ),
        ),
      );

      expect(shakeKey.currentState!.controller.isAnimating, isTrue);
      await tester.pump(const Duration(milliseconds: 140));
      await tester.pump();
      expect(shakeKey.currentState!.controller.isAnimating, isFalse);

      await tester.pumpWidget(testApp(const SizedBox.shrink()));
      expect(shakeKey.currentState, isNull);
    });
  });
}

Widget testApp(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(393, 852),
    builder: (BuildContext context, Widget? child) => MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: home,
    ),
  );
}

enum SampleState { loading, failure, loaded }

class SampleCubit extends Cubit<SampleState> {
  SampleCubit(super.initialState);
}
