import 'package:shopping/user/core/failures/failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_states.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/handlers/splash_handler.dart';

class SplashCubit extends Cubit<SplashStates> {
  final GetSplashResolutionUseCase getSplashResolutionUseCase;
  late final SplashHandler splashHandler;

  SplashCubit({required this.getSplashResolutionUseCase})
    : super(SplashStates.initial()) {
    splashHandler = SplashHandler(
      this,
      getSplashResolutionUseCase: getSplashResolutionUseCase,
    );
  }

  VideoPlayerController? get videoController => splashHandler.videoController;

  Future<Failure?> get videoInitializationFuture =>
      splashHandler.videoInitializationFuture;

  @override
  void emit(SplashStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await splashHandler.dispose();
    await super.close();
  }

  Future<void> gettingData() => splashHandler.gettingData();
}
