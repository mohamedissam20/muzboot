import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/features/authentication/presentation/splash/controller/splash_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/splash/controller/splash_states.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatelessWidget {
  final void Function(
    BuildContext context,
    AuthenticationStartupResolutionEntity resolution,
  )
  onNavigate;

  const SplashScreen({required this.onNavigate, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashStates>(
      listener: (BuildContext listenerContext, SplashStates state) {
        if (state is NavigateToStartupDestination && listenerContext.mounted) {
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
          child: Center(
            child: BlocSelector<SplashCubit, SplashStates, bool>(
              selector: (SplashStates state) =>
                  state.isVideoInitialized || state.videoFailure != null,
              builder: (BuildContext videoContext, bool isVideoReady) {
                final SplashCubit splashCubit = videoContext
                    .read<SplashCubit>();
                final VideoPlayerController? controller =
                    splashCubit.splashVideoPlayer.videoController;

                if (splashCubit.splashVideoPlayer.initializationFailure !=
                        null ||
                    controller == null) {
                  return const Text('خطأ في تحميل الفيديو');
                }

                if (!isVideoReady || !controller.value.isInitialized) {
                  return const SizedBox.shrink();
                }

                return AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
