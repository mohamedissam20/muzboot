import 'package:shopping/user/core/failures/failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_states.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/handlers/splash_handler.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_video_player.dart';

class SplashCubit extends Cubit<SplashStates> {
  final GetSplashResolutionUseCase getSplashResolutionUseCase;
  final SplashVideoPlayer splashVideoPlayer;
  late final SplashHandler splashHandler;

  SplashCubit({
    required this.getSplashResolutionUseCase,
    required this.splashVideoPlayer,
  }) : super(SplashStates.initial()) {
    splashHandler = SplashHandler(
      this,
      getSplashResolutionUseCase: getSplashResolutionUseCase,
      splashVideoPlayer: splashVideoPlayer,
    );
  }

  VideoPlayerController? get videoController =>
      splashVideoPlayer.videoController;

  Failure? get videoInitializationFailure =>
      splashVideoPlayer.initializationFailure;

  @override
  void emit(SplashStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  Future<void> gettingData() => splashHandler.gettingData();
}
