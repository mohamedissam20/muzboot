import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_splash_video_player.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatelessWidget {
  final AccountAccessSplashVideoPlayer splashVideoPlayer;
  final VoidCallback onSplashCompleted;

  const SplashScreen({
    required this.splashVideoPlayer,
    required this.onSplashCompleted,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
      selector: (AccountAccessState state) =>
          state.status != AccountAccessStatus.initial &&
          state.status != AccountAccessStatus.restoring &&
          state.status != AccountAccessStatus.working &&
          state.status != AccountAccessStatus.oauthWaiting,
      builder: (BuildContext context, bool startSplashAnimation) {
        final Brightness brightness = Theme.of(context).brightness;
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(0),
            child: AppBar(
              backgroundColor: Colors.transparent,
              systemOverlayStyle: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: brightness == Brightness.dark
                    ? Brightness.dark
                    : Brightness.light,
              ),
            ),
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            color: const Color(0xFF0185DC),
            child: Center(
              child: VideoPlayerWidget(
                splashVideoPlayer: splashVideoPlayer,
                autoPlay: startSplashAnimation,
                onCompleted: onSplashCompleted,
              ),
            ),
          ),
        );
      },
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final AccountAccessSplashVideoPlayer splashVideoPlayer;
  final bool autoPlay;
  final VoidCallback onCompleted;

  const VideoPlayerWidget({
    required this.splashVideoPlayer,
    required this.autoPlay,
    required this.onCompleted,
    super.key,
  });

  @override
  VideoPlayerWidgetState createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  bool isStartingVideo = false;
  bool hasCompletedSplash = false;
  bool hasReportedVideoFailure = false;

  VideoPlayerController get videoController =>
      widget.splashVideoPlayer.videoController;

  @override
  void initState() {
    super.initState();
    videoController.addListener(handleVideoProgress);
    scheduleVideoStart();
  }

  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoPlay == widget.autoPlay) return;
    if (widget.autoPlay) {
      scheduleVideoStart();
    } else {
      unawaited(pauseVideo());
    }
  }

  void scheduleVideoStart() {
    WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
      if (mounted) startVideoWhenReady();
    });
  }

  void startVideoWhenReady() {
    if (!widget.autoPlay || isStartingVideo || hasCompletedSplash) return;

    final Failure? initializationFailure =
        widget.splashVideoPlayer.initializationFailure;
    if (initializationFailure != null) {
      reportVideoFailure(initializationFailure, StackTrace.current);
      completeSplash();
      return;
    }
    if (!videoController.value.isInitialized ||
        videoController.value.isPlaying) {
      return;
    }

    isStartingVideo = true;
    unawaited(startVideo());
  }

  Future<void> startVideo() async {
    final Failure? failure = await widget.splashVideoPlayer.play();
    if (!mounted) return;
    if (failure != null) {
      reportVideoFailure(failure, failure.stackTrace ?? StackTrace.current);
      completeSplash();
    } else if (videoController.value.duration == Duration.zero) {
      completeSplash();
    }
    isStartingVideo = false;
  }

  Future<void> pauseVideo() async {
    final Failure? failure = await widget.splashVideoPlayer.pause();
    if (!mounted || failure == null) return;
    reportVideoFailure(failure, failure.stackTrace ?? StackTrace.current);
  }

  void handleVideoProgress() {
    if (videoController.value.isCompleted) {
      completeSplash();
      return;
    }

    final String? errorDescription = videoController.value.errorDescription;
    if (errorDescription != null) {
      reportVideoFailure(StateError(errorDescription), StackTrace.current);
      completeSplash();
    }
  }

  void reportVideoFailure(Object error, StackTrace stackTrace) {
    if (hasReportedVideoFailure) return;
    hasReportedVideoFailure = true;

    final Failure failure = FailureMapper.fromObject(error, stackTrace);
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: failure,
        stack: failure.stackTrace ?? stackTrace,
        library: 'Startup splash video',
        context: ErrorDescription('while loading or playing the splash video'),
      ),
    );
  }

  void completeSplash() {
    if (!mounted || hasCompletedSplash) return;
    hasCompletedSplash = true;
    widget.onCompleted();
  }

  @override
  void dispose() {
    videoController.removeListener(handleVideoProgress);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Failure? initializationFailure =
        widget.splashVideoPlayer.initializationFailure;
    if (initializationFailure != null) {
      return const Center(child: Text('خطأ في تحميل الفيديو'));
    }
    if (!videoController.value.isInitialized) {
      return const SizedBox.shrink();
    }

    if (widget.autoPlay &&
        !isStartingVideo &&
        !videoController.value.isPlaying) {
      WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
        if (mounted) startVideoWhenReady();
      });
    }

    return AspectRatio(
      aspectRatio: videoController.value.aspectRatio,
      child: VideoPlayer(videoController),
    );
  }
}
