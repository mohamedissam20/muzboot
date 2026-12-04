import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:video_player/video_player.dart';

class AccountAccessSplashVideoPlayer {
  static const String splashVideoAsset = 'assets/videos/splash.mp4';

  late final VideoPlayerController videoController;
  late final Future<void> initializationFuture;
  Failure? initializationFailure;
  bool isDisposed = false;

  AccountAccessSplashVideoPlayer() {
    videoController = VideoPlayerController.asset(splashVideoAsset);
    initializationFuture = initializeVideo();
  }

  Future<void> initialize() async {
    await initializationFuture;
  }

  Future<void> initializeVideo() async {
    try {
      await videoController.initialize();
      await videoController.pause();
    } catch (error, stackTrace) {
      initializationFailure = FailureMapper.fromObject(error, stackTrace);
    }
  }

  Future<Failure?> play() async {
    if (isDisposed) {
      return FailureMapper.fromObject(
        StateError('The splash video player has already been disposed'),
        StackTrace.current,
      );
    }
    if (!videoController.value.isInitialized) {
      return initializationFailure ??
          FailureMapper.fromObject(
            StateError('The splash video is not initialized'),
            StackTrace.current,
          );
    }

    try {
      await videoController.play();
      return null;
    } catch (error, stackTrace) {
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      return failure;
    }
  }

  Future<Failure?> pause() async {
    if (isDisposed ||
        !videoController.value.isInitialized ||
        !videoController.value.isPlaying) {
      return null;
    }

    try {
      await videoController.pause();
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace);
    }
  }

  void reportFailure(Failure failure, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: failure,
        stack: failure.stackTrace ?? stackTrace,
        library: 'Account access splash video',
        context: ErrorDescription(
          'while initializing or playing the splash video',
        ),
      ),
    );
  }

  Future<void> dispose() async {
    if (isDisposed) return;
    isDisposed = true;

    try {
      await initializationFuture;
      await videoController.dispose();
    } catch (error, stackTrace) {
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      reportFailure(failure, stackTrace);
    }
  }
}
