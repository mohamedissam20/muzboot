import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:video_player/video_player.dart';
import 'package:shopping/user/features/authentication/splash/controller/splash_cubit.dart';

import '../../../../core/router/routes.dart';
import '../controller/splash_states.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    return BlocListener<SplashCubit, SplashStates>(
      listener: (BuildContext listenerContext, SplashStates state) {
        if (state is NavigateTo) {
          if (state.route == Routes.homeScreen ||
              state.route == Routes.remindMeScreen) {
            navigationContext.go(state.route, extra: state.extra);
          } else {
            navigationContext.go(state.route);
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
                  Theme.of(navigationContext).brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness:
                  Theme.of(navigationContext).brightness == Brightness.dark
                  ? Brightness.dark
                  : Brightness.light,
            ),
          ),
        ),
        body: BlocSelector<SplashCubit, SplashStates, bool>(
          selector: (SplashStates state) => state.startIndicator,
          builder: (BuildContext context, bool startIndicator) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              color: Color(0xff0187dc),
              child: Center(
                child: AspectRatio(
                  aspectRatio:
                      AppConstants.splashVideoController.value.aspectRatio,
                  child: VideoPlayerWidget(
                    controller: AppConstants.splashVideoController,
                    initializationFuture:
                        AppConstants.splashVideoInitializationFuture,
                    autoPlay: startIndicator,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final VideoPlayerController controller;
  final Future<void> initializationFuture;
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
  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.autoPlay != widget.autoPlay) {
      if (widget.autoPlay) {
        widget.controller.play();
      } else {
        widget.controller.pause();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: widget.initializationFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('خطأ في تحميل الفيديو'));
        }

        if (snapshot.connectionState != ConnectionState.done ||
            !widget.controller.value.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }

        return VideoPlayer(widget.controller);
      },
    );
  }
}
