import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:video_player/video_player.dart';

class SplashVideoPlayer {
  static const String splashVideoAsset = 'assets/videos/splash.mp4';

  VideoPlayerController? videoController;
  Failure? initializationFailure;
  late final Future<void> initializationFuture;
  bool isDisposed = false;

  SplashVideoPlayer() {
    try {
      final VideoPlayerController controller = VideoPlayerController.asset(
        splashVideoAsset,
      );
      videoController = controller;
      initializationFuture = initializeController(controller);
    } catch (error, stackTrace) {
      initializationFailure = FailureMapper.fromObject(error, stackTrace);
      initializationFuture = Future<void>.value();
    }
  }

  Future<void> initialize() => initializationFuture;

  Future<void> initializeController(VideoPlayerController controller) async {
    try {
      await controller.initialize();
    } catch (error, stackTrace) {
      initializationFailure = FailureMapper.fromObject(error, stackTrace);
    }
  }

  Future<Failure?> play() async {
    final VideoPlayerController? controller = videoController;
    if (controller == null || !controller.value.isInitialized) {
      return initializationFailure;
    }

    try {
      await controller.play();
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace);
    }
  }

  Duration get duration {
    final VideoPlayerController? controller = videoController;
    if (controller == null || !controller.value.isInitialized) {
      return Duration.zero;
    }
    return controller.value.duration;
  }

  Future<void> dispose() async {
    if (isDisposed) return;
    isDisposed = true;

    final VideoPlayerController? controller = videoController;
    if (controller == null) return;

    try {
      await initializationFuture;
      await controller.dispose();
    } catch (error, stackTrace) {
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: failure,
          stack: failure.stackTrace ?? stackTrace,
          library: 'Authentication splash video',
          context: ErrorDescription('while disposing the splash video'),
        ),
      );
    } finally {
      videoController = null;
    }
  }
}
