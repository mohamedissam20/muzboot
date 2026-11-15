import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_states.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_video_player.dart';

class SplashHandler {
  final SplashCubit cubit;
  final GetSplashResolutionUseCase getSplashResolutionUseCase;
  final SplashVideoPlayer splashVideoPlayer;
  bool hasStarted = false;

  SplashHandler(
    this.cubit, {
    required this.getSplashResolutionUseCase,
    required this.splashVideoPlayer,
  });

  Future<void> gettingData() async {
    if (cubit.isClosed || hasStarted) return;
    hasStarted = true;

    await Future<void>.delayed(const Duration(seconds: 2));
    if (cubit.isClosed) return;

    final Either<Failure, SplashResolutionEntity> result =
        await getSplashResolutionUseCase.call();

    if (cubit.isClosed) return;

    final SplashResolutionEntity resolution;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a splash-resolution failure'),
      );
      resolution = SplashResolutionEntity(
        destination: SplashDestination.register,
        warning: failure,
      );
    } else {
      resolution = result.getOrElse(
        () => throw StateError('Expected a splash resolution'),
      );
    }

    await startTheVideo();
    if (cubit.isClosed) return;

    if (resolution.warning != null) {
      showToast(text: resolution.warning!.message, state: ToastStates.warning);
    }
    cubit.emit(NavigateTo(resolution: resolution));
  }

  Future<void> startTheVideo() async {
    if (cubit.isClosed) return;

    await splashVideoPlayer.initialize();

    if (cubit.isClosed) return;
    final Failure? videoInitializationFailure =
        splashVideoPlayer.initializationFailure;
    if (videoInitializationFailure != null) {
      showToast(
        text: videoInitializationFailure.message,
        state: ToastStates.warning,
      );
    } else {
      final Failure? videoPlaybackFailure = await splashVideoPlayer.play();
      if (cubit.isClosed) return;
      if (videoPlaybackFailure != null) {
        showToast(
          text: videoPlaybackFailure.message,
          state: ToastStates.warning,
        );
      }
    }
    await Future<void>.delayed(
      splashVideoPlayer.duration + const Duration(milliseconds: 150),
    );
  }
}
