import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_states.dart';
import 'package:shopping/user/features/authentication/splash/presentation/screen/splash_screen.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'splash_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel toastChannel = MethodChannel(
    'PonnamKarthik/fluttertoast',
  );
  final VideoPlayerPlatform initialVideoPlayerPlatform =
      VideoPlayerPlatform.instance;
  late FakeVideoPlayerPlatform videoPlayerPlatform;

  setUp(() {
    videoPlayerPlatform = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = videoPlayerPlatform;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          toastChannel,
          (MethodCall call) async => null,
        );
  });

  tearDown(() {
    VideoPlayerPlatform.instance = initialVideoPlayerPlatform;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  test(
    'starts once and navigates after the startup and video delays',
    () async {
      final FakeSessionManagementRepository sessionRepository =
          FakeSessionManagementRepository()
            ..sessionStatusCall = () async =>
                const Right(SessionStatusEntity(isLoggedIn: true));
      videoPlayerPlatform.duration = const Duration(milliseconds: 100);
      final SplashCubit cubit = createSplashCubit(
        onboardingResult: const Right(true),
        sessionRepository: sessionRepository,
      );
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      final Future<void> firstRun = cubit.gettingData();
      final Future<void> duplicateRun = cubit.gettingData();
      await Future.wait<void>(<Future<void>>[firstRun, duplicateRun]);

      expect(cubit.state.startIndicator, isTrue);
      expect(videoPlayerPlatform.createCalls, 1);
      expect(cubit.state, isA<NavigateTo>());
      expect(
        (cubit.state as NavigateTo).resolution.destination,
        SplashDestination.home,
      );
      expect(sessionRepository.sessionStatusCalls, 1);
    },
  );

  test(
    'does not resolve startup when the Cubit closes before the delay',
    () async {
      final FakeSplashRepository splashRepository = FakeSplashRepository(
        result: const Right(true),
      );
      final FakeSessionManagementRepository sessionRepository =
          FakeSessionManagementRepository();
      final SplashCubit cubit = createSplashCubit(
        onboardingResult: splashRepository.result,
        sessionRepository: sessionRepository,
        splashRepository: splashRepository,
      );

      final Future<void> startup = cubit.gettingData();
      await cubit.close();
      await startup;

      expect(splashRepository.calls, 0);
      expect(sessionRepository.sessionStatusCalls, 0);
      expect(videoPlayerPlatform.disposeCalls, 1);
    },
  );

  test('does not navigate when a session read completes after close', () async {
    final Completer<Either<Failure, SessionStatusEntity>> sessionCompleter =
        Completer<Either<Failure, SessionStatusEntity>>();
    final FakeSessionManagementRepository sessionRepository =
        FakeSessionManagementRepository()
          ..sessionStatusCall = () => sessionCompleter.future;
    final SplashCubit cubit = createSplashCubit(
      onboardingResult: const Right(true),
      sessionRepository: sessionRepository,
    );

    final Future<void> startup = cubit.gettingData();
    await Future<void>.delayed(const Duration(seconds: 2));
    await Future<void>.delayed(Duration.zero);
    expect(sessionRepository.sessionStatusCalls, 1);

    await cubit.close();
    sessionCompleter.complete(
      const Right(SessionStatusEntity(isLoggedIn: true)),
    );
    await startup;

    expect(cubit.state, isNot(isA<NavigateTo>()));
    expect(videoPlayerPlatform.disposeCalls, 1);
  });

  testWidgets('shows accessible fallback and routes on a narrow dark screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    videoPlayerPlatform.failInitialization = true;
    final FakeSessionManagementRepository sessionRepository =
        FakeSessionManagementRepository();
    final SplashCubit? createdCubit = await tester.runAsync(
      () async => createSplashCubit(
        onboardingResult: const Right(true),
        sessionRepository: sessionRepository,
      ),
    );
    final SplashCubit cubit =
        createdCubit ?? (throw StateError('Expected a SplashCubit'));
    final List<SplashResolutionEntity> navigations = <SplashResolutionEntity>[];
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (BuildContext context, Widget? child) => MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(),
          ),
          home: BlocProvider<SplashCubit>.value(
            value: cubit,
            child: SplashScreen(
              onNavigate:
                  (BuildContext context, SplashResolutionEntity resolution) {
                    navigations.add(resolution);
                  },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final Failure? videoInitializationFailure = await tester.runAsync<Failure?>(
      () async => await cubit.videoInitializationFuture,
    );
    expect(videoInitializationFailure, isNotNull);
    await tester.pump();
    cubit.emit(
      NavigateTo(
        previousState: cubit.state,
        resolution: const SplashResolutionEntity(
          destination: SplashDestination.remindMe,
        ),
      ),
    );
    await tester.pump();

    expect(navigations, hasLength(1));
    expect(navigations.single.destination, SplashDestination.remindMe);
    expect(find.byType(Text), findsOneWidget);
    final SemanticsHandle semantics = tester.ensureSemantics();
    final SemanticsNode fallbackSemantics = tester.getSemantics(
      find.byType(Text),
    );
    expect(fallbackSemantics.label, isNotEmpty);
    semantics.dispose();
    expect(tester.takeException(), isNull);
    expect(videoPlayerPlatform.disposeCalls, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(cubit.close);
    expect(videoPlayerPlatform.disposeCalls, 1);
  });

  testWidgets('shows a readable fallback for a video failure', (
    WidgetTester tester,
  ) async {
    final VideoPlayerController controller = VideoPlayerController.asset(
      'test/splash.mp4',
    );
    await tester.runAsync(controller.initialize);
    final Failure failure = UnknownFailure(message: 'video setup failed');
    final Future<Failure?> initializationFuture = Future<Failure?>.value(
      failure,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (BuildContext context, Widget? child) => MaterialApp(
          home: Scaffold(
            body: VideoPlayerWidget(
              controller: controller,
              initializationFuture: initializationFuture,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('video setup failed'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(controller.dispose);
    expect(videoPlayerPlatform.disposeCalls, 1);
  });
}

SplashCubit createSplashCubit({
  required Either<Failure, bool> onboardingResult,
  required FakeSessionManagementRepository sessionRepository,
  FakeSplashRepository? splashRepository,
}) {
  final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
    repositoryAbstraction:
        splashRepository ?? FakeSplashRepository(result: onboardingResult),
    sessionManagementRepositoryAbstraction: sessionRepository,
  );
  return SplashCubit(getSplashResolutionUseCase: useCase);
}
