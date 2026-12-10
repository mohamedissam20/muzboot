import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/get_authentication_startup_resolution_use_case.dart';

import 'splash_states.dart';
import 'splash_video_player.dart';

class SplashCubit extends Cubit<SplashStates> {
  final GetAuthenticationStartupResolutionUseCase
  getAuthenticationStartupResolutionUseCase;
  final SplashVideoPlayer splashVideoPlayer;
  CancelToken? startupCancelToken;
  bool hasStarted = false;

  SplashCubit({
    required this.getAuthenticationStartupResolutionUseCase,
    required this.splashVideoPlayer,
  }) : super(
         SplashStates.initial(
           isVideoInitialized:
               splashVideoPlayer.videoController?.value.isInitialized ?? false,
           videoFailure: splashVideoPlayer.initializationFailure,
         ),
       );

  @override
  void emit(SplashStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    startupCancelToken?.cancel();
    startupCancelToken = null;
    await super.close();
  }

  Future<void> start() async {
    if (isClosed || hasStarted) return;
    hasStarted = true;

    await splashVideoPlayer.initialize();
    if (isClosed) return;

    if (!state.isVideoInitialized &&
        splashVideoPlayer.videoController?.value.isInitialized == true) {
      emit(state.copyWith(isVideoInitialized: true));
    } else if (splashVideoPlayer.initializationFailure != null) {
      emit(
        state.copyWith(videoFailure: splashVideoPlayer.initializationFailure),
      );
    }

    await Future<void>.delayed(const Duration(seconds: 2));
    if (isClosed) return;

    startupCancelToken?.cancel();
    startupCancelToken = CancelToken();

    final Either<Failure, AuthenticationStartupResolutionEntity> result;
    try {
      result = await getAuthenticationStartupResolutionUseCase.call(
        cancelToken: startupCancelToken!,
      );
    } finally {
      startupCancelToken?.cancel();
      startupCancelToken = null;
    }

    if (isClosed) return;

    final AuthenticationStartupResolutionEntity resolution;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected an authentication-startup failure'),
      );
      resolution = AuthenticationStartupResolutionEntity(
        destination: AuthenticationStartupDestination.register,
        warning: failure,
      );
    } else {
      resolution = result.getOrElse(
        () => throw StateError('Expected an authentication-startup result'),
      );
    }

    await playVideoAndWait();
    if (isClosed) return;

    if (resolution.warning != null) {
      showToast(text: resolution.warning!.message, state: ToastStates.warning);
    }

    emit(
      NavigateToStartupDestination(
        previousState: state,
        resolution: resolution,
      ),
    );
  }

  Future<void> playVideoAndWait() async {
    await splashVideoPlayer.initialize();
    if (isClosed) return;

    final Failure? initializationFailure =
        splashVideoPlayer.initializationFailure;

    if (splashVideoPlayer.videoController == null ||
        initializationFailure != null) {
      if (initializationFailure != null) {
        showToast(
          text: initializationFailure.message,
          state: ToastStates.warning,
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return;
    }

    final Failure? playbackFailure = await splashVideoPlayer.play();
    if (playbackFailure != null) {
      showToast(text: playbackFailure.message, state: ToastStates.warning);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return;
    }

    await Future<void>.delayed(
      splashVideoPlayer.duration + const Duration(milliseconds: 150),
    );
  }
}
