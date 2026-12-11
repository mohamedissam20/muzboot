import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/get_authentication_startup_resolution_use_case.dart';
import 'package:shopping/user/modules/authentication/features/splash/controller/splash_cubit.dart';
import 'package:shopping/user/modules/authentication/features/splash/controller/splash_states.dart';
import 'package:shopping/user/modules/authentication/features/splash/controller/splash_video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'authentication_presentation_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final VideoPlayerPlatform initialVideoPlayerPlatform =
      VideoPlayerPlatform.instance;
  late AuthenticationVideoPlayerPlatformFake videoPlayerPlatform;

  setUp(() {
    videoPlayerPlatform = AuthenticationVideoPlayerPlatformFake();
    VideoPlayerPlatform.instance = videoPlayerPlatform;
  });

  tearDown(() {
    VideoPlayerPlatform.instance = initialVideoPlayerPlatform;
  });

  test('starts once and emits the authenticated startup destination', () async {
    final AuthenticationPresentationRepositoryFake
    repository = AuthenticationPresentationRepositoryFake()
      ..result =
          Future<Either<Failure, AuthenticationStartupResolutionEntity>>.value(
            Right(
              AuthenticationStartupResolutionEntity(
                destination: AuthenticationStartupDestination.home,
                authenticationUserEntity: authenticationPresentationTestUser(),
              ),
            ),
          );
    final SplashVideoPlayer splashVideoPlayer = SplashVideoPlayer();
    final SplashCubit cubit = SplashCubit(
      getAuthenticationStartupResolutionUseCase:
          GetAuthenticationStartupResolutionUseCase(
            authenticationRepositoryAbstraction: repository,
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
    final AuthenticationStartupResolutionEntity resolution =
        (cubit.state as NavigateToStartupDestination).resolution;
    expect(resolution.destination, AuthenticationStartupDestination.home);
    expect(resolution.authenticationUserEntity?.id, 'test-user');
    expect(repository.invocations, hasLength(1));
    expect(
      repository.invocations.single.memberName,
      #getAuthenticationStartupResolution,
    );
    expect(videoPlayerPlatform.createCalls, 1);
    expect(videoPlayerPlatform.playCalls, 1);
  });

  test('does not resolve startup after the Splash Cubit closes', () async {
    final AuthenticationPresentationRepositoryFake
    repository = AuthenticationPresentationRepositoryFake()
      ..result =
          Future<Either<Failure, AuthenticationStartupResolutionEntity>>.value(
            const Right(
              AuthenticationStartupResolutionEntity(
                destination: AuthenticationStartupDestination.register,
              ),
            ),
          );
    final SplashVideoPlayer splashVideoPlayer = SplashVideoPlayer();
    final SplashCubit cubit = SplashCubit(
      getAuthenticationStartupResolutionUseCase:
          GetAuthenticationStartupResolutionUseCase(
            authenticationRepositoryAbstraction: repository,
          ),
      splashVideoPlayer: splashVideoPlayer,
    );

    final Future<void> start = cubit.start();
    await splashVideoPlayer.initialize();
    await cubit.close();
    await start;
    await splashVideoPlayer.dispose();

    expect(repository.invocations, isEmpty);
    expect(cubit.state, isNot(isA<NavigateToStartupDestination>()));
    expect(videoPlayerPlatform.disposeCalls, 1);
  });
}
