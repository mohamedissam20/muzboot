import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

const MethodChannel authenticationToastChannel = MethodChannel(
  'PonnamKarthik/fluttertoast',
);
final List<MethodCall> authenticationToastMethodCalls = <MethodCall>[];

void setAuthenticationToastMethodHandler() {
  authenticationToastMethodCalls.clear();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        authenticationToastChannel,
        (MethodCall methodCall) async {
          authenticationToastMethodCalls.add(methodCall);
          return null;
        },
      );
}

void clearAuthenticationToastMethodCalls() {
  authenticationToastMethodCalls.clear();
}

void clearAuthenticationToastMethodHandler() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(authenticationToastChannel, null);
}

Widget authenticationPresentationTestApp({required Widget content}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    child: content,
    builder: (BuildContext context, Widget? child) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

class AuthenticationPresentationRepositoryFake
    implements AuthenticationRepositoryAbstraction {
  final List<Invocation> invocations = <Invocation>[];
  final Map<Symbol, Object?> methodResults = <Symbol, Object?>{};
  Object? result;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    invocations.add(invocation);
    if (methodResults.containsKey(invocation.memberName)) {
      return methodResults[invocation.memberName];
    }
    return result;
  }
}

AuthenticationUserEntity authenticationPresentationTestUser() {
  return const AuthenticationUserEntity(
    id: 'test-user',
    email: 'person@example.test',
    emailConfirmedAt: '2026-01-01T00:00:00Z',
  );
}

SessionEntity authenticationPresentationTestSession() {
  return SessionEntity(
    accessToken: 'access-token',
    tokenType: 'bearer',
    expiresIn: 3600,
    expiresAt: 1900000000,
    refreshToken: 'refresh-token',
    user: authenticationPresentationTestUser(),
  );
}

class AuthenticationVideoPlayerPlatformFake extends VideoPlayerPlatform {
  AuthenticationVideoPlayerPlatformFake({
    this.duration = Duration.zero,
    this.failInitialization = false,
  });

  Duration duration;
  bool failInitialization;
  int nextPlayerId = 0;
  int createCalls = 0;
  int disposeCalls = 0;
  int playCalls = 0;

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    createCalls++;
    final int playerId = nextPlayerId++;
    return playerId;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) async* {
    if (failInitialization) {
      throw PlatformException(
        code: 'VideoError',
        message: 'video initialization failed',
      );
    }
    yield VideoEvent(
      eventType: VideoEventType.initialized,
      size: const Size(100, 100),
      duration: duration,
    );
  }

  @override
  Future<void> dispose(int playerId) async {
    disposeCalls++;
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> play(int playerId) async {
    playCalls++;
  }

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Future<void> seekTo(int playerId, Duration position) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.shrink();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
