import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_token/domain/entities/startup_session_resolution_entity.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';
import 'package:shopping/user/modules/splash/data/repository_implementation/splash_repository_implementation.dart';
import 'package:shopping/user/modules/splash/data/data_source/local/splash_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/splash/domain/entities/splash_startup_resolution_entity.dart';
import 'package:shopping/user/modules/splash/domain/repository_abstraction/splash_repository_abstraction.dart';
import 'package:shopping/user/modules/splash/domain/use_cases/get_splash_startup_resolution_use_case.dart';
import 'package:shopping/user/modules/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/modules/splash/presentation/controller/splash_states.dart';
import 'package:shopping/user/modules/splash/presentation/controller/splash_video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class SplashLocalDataSourceFake implements SplashLocalDataSourceAbstraction {
  @override
  Either<Failure, bool> getOnboardingComplete() => const Right(true);
}

class RefreshTokenRepositoryFake implements RefreshTokenRepositoryAbstraction {
  final List<String> calls = <String>[];
  StartupSessionResolutionEntity startupSessionResolution =
      const StartupSessionResolutionEntity(hasRememberedAccount: false);

  @override
  Future<Either<Failure, StartupSessionResolutionEntity>>
  resolveStartupSession({required CancelToken cancelToken}) async {
    calls.add('resolveStartupSession');
    return Right(startupSessionResolution);
  }
}

class SplashVideoPlayerPlatformFake extends VideoPlayerPlatform {
  int createCalls = 0;
  int disposeCalls = 0;
  int playCalls = 0;
  int nextPlayerId = 0;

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
    yield VideoEvent(
      eventType: VideoEventType.initialized,
      size: Size(100, 100),
      duration: Duration.zero,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final VideoPlayerPlatform initialVideoPlayerPlatform =
      VideoPlayerPlatform.instance;
  late SplashVideoPlayerPlatformFake videoPlayerPlatform;

  setUp(() {
    videoPlayerPlatform = SplashVideoPlayerPlatformFake();
    VideoPlayerPlatform.instance = videoPlayerPlatform;
  });

  tearDown(() {
    VideoPlayerPlatform.instance = initialVideoPlayerPlatform;
  });

  test('starts once and emits the authenticated startup destination', () async {
    final RefreshTokenRepositoryFake refreshTokenRepository =
        RefreshTokenRepositoryFake()
          ..startupSessionResolution = const StartupSessionResolutionEntity(
            hasRememberedAccount: false,
            session: SessionEntity(
              accessToken: 'access-token',
              tokenType: 'bearer',
              expiresIn: 3600,
              refreshToken: 'refresh-token',
              user: AuthenticationUserEntity(id: 'test-user'),
            ),
          );
    final SplashVideoPlayer splashVideoPlayer = SplashVideoPlayer();
    final SplashCubit cubit = SplashCubit(
      getSplashStartupResolutionUseCase: GetSplashStartupResolutionUseCase(
        splashRepositoryAbstraction: SplashRepositoryImplementation(
          localDataSourceAbstraction: SplashLocalDataSourceFake(),
        ),
        refreshTokenRepositoryAbstraction: refreshTokenRepository,
      ),
      splashVideoPlayer: splashVideoPlayer,
    );
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
      await splashVideoPlayer.dispose();
    });

    final Future<void> firstStart = cubit.start();
    final Future<void> duplicateStart = cubit.start();
    await Future.wait<void>(<Future<void>>[firstStart, duplicateStart]);

    expect(cubit.state, isA<NavigateToStartupDestination>());
    final SplashStartupResolutionEntity resolution =
        (cubit.state as NavigateToStartupDestination).resolution;
    expect(resolution.destination, SplashStartupDestination.basicInfo);
    expect(resolution.user?.id, 'test-user');
    expect(refreshTokenRepository.calls, <String>['resolveStartupSession']);
    expect(videoPlayerPlatform.createCalls, 1);
    expect(videoPlayerPlatform.playCalls, 1);
  });

  test('does not resolve startup after the Splash Cubit closes', () async {
    final RefreshTokenRepositoryFake refreshTokenRepository =
        RefreshTokenRepositoryFake();
    final SplashVideoPlayer splashVideoPlayer = SplashVideoPlayer();
    final SplashCubit cubit = SplashCubit(
      getSplashStartupResolutionUseCase: GetSplashStartupResolutionUseCase(
        splashRepositoryAbstraction: SplashRepositoryImplementation(
          localDataSourceAbstraction: SplashLocalDataSourceFake(),
        ),
        refreshTokenRepositoryAbstraction: refreshTokenRepository,
      ),
      splashVideoPlayer: splashVideoPlayer,
    );

    final Future<void> start = cubit.start();
    await splashVideoPlayer.initialize();
    await cubit.close();
    await start;
    await splashVideoPlayer.dispose();

    expect(refreshTokenRepository.calls, isEmpty);
    expect(cubit.state, isNot(isA<NavigateToStartupDestination>()));
    expect(videoPlayerPlatform.disposeCalls, 1);
  });
}
