import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/splash_repository_abstraction.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class FakeSplashRepository implements SplashRepositoryAbstraction {
  FakeSplashRepository({required this.result});

  Either<Failure, bool> result;
  int calls = 0;

  @override
  Either<Failure, bool> getOnboardingComplete() {
    calls++;
    return result;
  }
}

class FakeSplashLocalDataSource implements LocalDataSourceAbstraction {
  FakeSplashLocalDataSource({required this.result});

  Either<Failure, bool> result;
  int calls = 0;

  @override
  Either<Failure, bool> getOnboardingComplete() {
    calls++;
    return result;
  }
}

class FakeSessionManagementRepository
    implements SessionManagementRepositoryAbstraction {
  Future<Either<Failure, SessionStatusEntity>> Function()? sessionStatusCall;
  Future<Either<Failure, bool>> Function()? rememberMeCall;
  int sessionStatusCalls = 0;
  int rememberMeCalls = 0;

  @override
  Future<Either<Failure, SessionStatusEntity>> getSessionStatus() {
    sessionStatusCalls++;
    return sessionStatusCall?.call() ??
        Future<Either<Failure, SessionStatusEntity>>.value(
          const Right(SessionStatusEntity(isLoggedIn: false)),
        );
  }

  @override
  Future<Either<Failure, bool>> getWasRememberMe() {
    rememberMeCalls++;
    return rememberMeCall?.call() ??
        Future<Either<Failure, bool>>.value(const Right(false));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  FakeVideoPlayerPlatform({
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
