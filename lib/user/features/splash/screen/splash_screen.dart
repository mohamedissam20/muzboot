import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:shopping/user/features/splash/controller/splash_cubit.dart';

import '../../../core/router/routes.dart';
import '../controller/splash_states.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    return BlocListener<SplashCubit, SplashStates>(
      listener: (BuildContext listenerContext, SplashStates state) {
        if (state is NavigateTo) {
          // to make logout animation not working because it will make comeFrom != null
          navTracker.toPath = Routes.splashScreen;
          navigationContext.trackedGo(state.route);
        }
      },
      child: SafeArea(
        child: BlocSelector<SplashCubit, SplashStates, bool>(
          selector: (SplashStates state) => state.startIndicator,
          builder: (BuildContext _, bool startIndicator) {
            return VideoPlayerWidget(
              videoPath: 'assets/videos/splash.mp4',
              autoPlay: startIndicator,
              isAsset: true,
            );
          },
        ),
      ),
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String videoPath;
  final bool autoPlay;
  final bool isAsset;

  const VideoPlayerWidget({
    required this.videoPath,
    this.autoPlay = false,
    this.isAsset = false,
    super.key,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  void _initializeController() {
    if (widget.isAsset) {
      _controller = VideoPlayerController.asset(widget.videoPath);
    } else {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoPath));
    }

    _initializeVideoPlayerFuture = _controller.initialize().then((_) {
      if (!mounted) return;

      if (widget.autoPlay) {
        _controller.play();
      }

      setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.videoPath != widget.videoPath || oldWidget.isAsset != widget.isAsset) {
      _controller.dispose();
      _initializeController();

      if (mounted) {
        setState(() {});
      }

      return;
    }

    if (oldWidget.autoPlay != widget.autoPlay) {
      if (widget.autoPlay) {
        _controller.play();
      } else {
        _controller.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('خطأ في تحميل الفيديو'),
          );
        }

        if (snapshot.connectionState != ConnectionState.done ||
            !_controller.value.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            VideoPlayer(_controller),
          ],
        );
      },
    );
  }
}
