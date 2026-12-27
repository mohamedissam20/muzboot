import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/on_boarding/core/routes/on_boarding_route_paths.dart';
import 'package:shopping/user/modules/splash/domain/entities/splash_startup_resolution_entity.dart';
import 'package:shopping/user/modules/splash/domain/use_cases/get_splash_startup_resolution_use_case.dart';

import 'splash_states.dart';
import 'splash_video_player.dart';

class SplashCubit extends Cubit<SplashStates> {
  final GetSplashStartupResolutionUseCase getSplashStartupResolutionUseCase;
  final SplashVideoPlayer splashVideoPlayer;
  CancelToken? startupCancelToken;
  bool hasStarted = false;

  SplashCubit({
    required this.getSplashStartupResolutionUseCase,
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

  void onNavigate({
    required BuildContext navigationContext,
    required SplashStartupResolutionEntity resolution,
  }) {
    switch (resolution.destination) {
      case SplashStartupDestination.onboarding:
        navigationContext.go(OnBoardingRoutePaths.onBoardingScreen);
        break;
      case SplashStartupDestination.register:
        navigationContext.go(AuthenticationRoutePaths.registerScreen);
        break;
      case SplashStartupDestination.rememberedAccount:
        navigationContext.go(
          AuthenticationRoutePaths.rememberMeScreen,
          extra: resolution.rememberedSession,
        );
        break;
      case SplashStartupDestination.sessionRecovery:
        navigationContext.go(
          ApplicationRoutePaths.homeScreen,
          extra: const SessionRecoveryApplicationEntry(),
        );
        break;
      case SplashStartupDestination.basicInfo:
        final AuthenticationUserEntity? basicInfoUser = resolution.user;
        if (basicInfoUser == null) {
          navigationContext.go(AuthenticationRoutePaths.registerScreen);
        } else {
          navigationContext.go(
            ApplicationRoutePaths.basicInfoScreen,
            extra: ApplicationEntry.forUser(basicInfoUser),
          );
        }
        break;
      case SplashStartupDestination.atLeastOneLocation:
        final AuthenticationUserEntity? locationUser = resolution.user;
        if (locationUser == null) {
          navigationContext.go(AuthenticationRoutePaths.registerScreen);
        } else {
          navigationContext.go(
            ApplicationRoutePaths.atLeastOneLocationScreen,
            extra: ApplicationEntry.forUser(locationUser),
          );
        }
        break;
      case SplashStartupDestination.home:
        final AuthenticationUserEntity? homeUser = resolution.user;
        if (homeUser == null) {
          navigationContext.go(AuthenticationRoutePaths.registerScreen);
        } else {
          navigationContext.go(
            ApplicationRoutePaths.homeScreen,
            extra: ApplicationEntry.forUser(homeUser),
          );
        }
        break;
    }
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

    final Either<Failure, SplashStartupResolutionEntity> result;
    try {
      result = await getSplashStartupResolutionUseCase.call(
        cancelToken: startupCancelToken!,
      );
    } finally {
      startupCancelToken?.cancel();
      startupCancelToken = null;
    }

    if (isClosed) return;

    final SplashStartupResolutionEntity resolution;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a Splash startup-resolution failure'),
      );
      resolution = SplashStartupResolutionEntity(
        destination: SplashStartupDestination.register,
        warning: failure,
      );
    } else {
      resolution = result.getOrElse(
        () => throw StateError('Expected a Splash startup-resolution result'),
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
