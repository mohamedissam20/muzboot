import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_states.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatelessWidget {
  final void Function(BuildContext context, SplashResolutionEntity resolution)
  onNavigate;

  const SplashScreen({required this.onNavigate, super.key});

  @override
  Widget build(BuildContext context) {
    final SplashCubit splashCubit = context.read<SplashCubit>();
    return BlocListener<SplashCubit, SplashStates>(
      listener: (BuildContext listenerContext, SplashStates state) {
        if (state is NavigateTo && listenerContext.mounted) {
          try {
            onNavigate(listenerContext, state.resolution);
          } catch (error, stackTrace) {
            final Failure failure = FailureMapper.fromObject(error, stackTrace);
            showToast(text: failure.message, state: ToastStates.error);
          }
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(0),
          child: AppBar(
            backgroundColor: Colors.transparent,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  Theme.of(context).brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness:
                  Theme.of(context).brightness == Brightness.dark
                  ? Brightness.dark
                  : Brightness.light,
            ),
          ),
        ),
        body: BlocSelector<SplashCubit, SplashStates, bool>(
          selector: (SplashStates state) => state.startIndicator,
          builder: (BuildContext context, bool startIndicator) {
            final VideoPlayerController? activeVideoController =
                splashCubit.videoController;
            final Widget videoPlayer = activeVideoController == null
                ? Center(
                    child: Text(
                      'تعذّر تحميل فيديو البداية',
                      style: TextStyles.font14Regular(context: context)
                          .copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                    ),
                  )
                : VideoPlayerWidget(
                    controller: activeVideoController,
                    initializationFuture: splashCubit.videoInitializationFuture,
                    autoPlay: startIndicator,
                  );
            return ColoredBox(
              color: const Color(0xFF0187DC),
              child: Center(child: videoPlayer),
            );
          },
        ),
      ),
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final VideoPlayerController controller;
  final Future<Failure?> initializationFuture;
  final bool autoPlay;

  const VideoPlayerWidget({
    required this.controller,
    required this.initializationFuture,
    this.autoPlay = false,
    super.key,
  });

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  Failure? playbackFailure;

  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoPlay != widget.autoPlay) {
      unawaited(updatePlayback());
    }
  }

  Future<void> updatePlayback() async {
    if (!widget.controller.value.isInitialized) return;

    try {
      if (widget.autoPlay) {
        await widget.controller.play();
      } else {
        await widget.controller.pause();
      }
    } catch (error, stackTrace) {
      if (!mounted) return;
      setState(
        () => playbackFailure = FailureMapper.fromObject(error, stackTrace),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Failure?>(
      future: widget.initializationFuture,
      builder: (BuildContext context, AsyncSnapshot<Failure?> snapshot) {
        final Failure? initializationFailure =
            snapshot.data ??
            (snapshot.hasError
                ? FailureMapper.fromObject(snapshot.error!, snapshot.stackTrace)
                : null);
        if (snapshot.hasError ||
            !widget.controller.value.isInitialized ||
            playbackFailure != null ||
            initializationFailure != null) {
          return Center(
            child: Text(
              playbackFailure?.message ??
                  initializationFailure?.message ??
                  'تعذّر تحميل فيديو البداية',
              style: TextStyles.font14Regular(
                context: context,
              ).copyWith(color: Theme.of(context).colorScheme.onPrimary),
            ),
          );
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        return VideoPlayer(widget.controller);
      },
    );
  }
}
