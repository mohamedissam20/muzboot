import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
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
    final VideoPlayerController? activeVideoController =
        splashCubit.videoController;
    final Widget videoPlayer =
        activeVideoController == null ||
            splashCubit.videoInitializationFailure != null
        ? const Text('خطأ في تحميل الفيديو')
        : AspectRatio(
            aspectRatio: activeVideoController.value.aspectRatio,
            child: VideoPlayer(activeVideoController),
          );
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
        body: Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFF0187DC),
          child: Center(child: videoPlayer),
        ),
      ),
    );
  }
}
