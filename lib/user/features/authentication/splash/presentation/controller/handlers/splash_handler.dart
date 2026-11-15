import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_states.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_cubit.dart';
import 'package:video_player/video_player.dart';

class SplashHandler {
  static const String splashVideoAsset = 'assets/videos/splash.mp4';

  final SplashCubit cubit;
  final GetSplashResolutionUseCase getSplashResolutionUseCase;

  VideoPlayerController? videoController;
  late final Future<Failure?> videoInitializationFuture;
  bool hasStarted = false;
  bool isDisposed = false;

  SplashHandler(this.cubit, {required this.getSplashResolutionUseCase}) {
    try {
      final VideoPlayerController controller = VideoPlayerController.asset(
        splashVideoAsset,
      );
      videoController = controller;
      videoInitializationFuture = controller.initialize().then<Failure?>(
        (initializationResult) => null,
        onError: (Object error, StackTrace stackTrace) =>
            FailureMapper.fromObject(error, stackTrace),
      );
    } catch (error, stackTrace) {
      videoController = null;
      videoInitializationFuture = Future<Failure?>.value(
        FailureMapper.fromObject(error, stackTrace),
      );
    }
  }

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
    cubit.emit(NavigateTo(previousState: cubit.state, resolution: resolution));
  }

  Future<void> startTheVideo() async {
    if (cubit.isClosed) return;

    Failure? videoInitializationFailure;
    try {
      videoInitializationFailure = await videoInitializationFuture;
    } catch (error, stackTrace) {
      videoInitializationFailure = FailureMapper.fromObject(error, stackTrace);
    }

    if (cubit.isClosed) return;
    if (videoInitializationFailure != null) {
      showToast(
        text: videoInitializationFailure.message,
        state: ToastStates.warning,
      );
    }
    cubit.emit(cubit.state.copyWith(startIndicator: true));

    final VideoPlayerController? currentVideoController = videoController;
    final Duration videoDuration =
        currentVideoController != null &&
            currentVideoController.value.isInitialized
        ? currentVideoController.value.duration
        : Duration.zero;
    await Future<void>.delayed(
      videoDuration + const Duration(milliseconds: 150),
    );
  }

  Future<void> dispose() async {
    if (isDisposed) return;
    isDisposed = true;

    final VideoPlayerController? currentVideoController = videoController;
    if (currentVideoController == null) return;

    try {
      await videoInitializationFuture;
      await currentVideoController.dispose();
    } catch (error, stackTrace) {
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: failure,
          stack: failure.stackTrace ?? stackTrace,
          library: 'Splash video controller',
          context: ErrorDescription('while disposing the splash video'),
        ),
      );
    } finally {
      videoController = null;
    }
  }
}
