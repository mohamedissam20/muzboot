import 'package:get_it/get_it.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/get_authentication_startup_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/splash/controller/splash_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/splash/controller/splash_video_player.dart';

void registerSplashPresentationDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<SplashVideoPlayer>()) {
    serviceLocator.registerLazySingleton<SplashVideoPlayer>(
      SplashVideoPlayer.new,
      dispose: (SplashVideoPlayer splashVideoPlayer) =>
          splashVideoPlayer.dispose(),
    );
  }

  if (!serviceLocator.isRegistered<SplashCubit>()) {
    serviceLocator.registerFactory<SplashCubit>(
      () => SplashCubit(
        getAuthenticationStartupResolutionUseCase:
            serviceLocator<GetAuthenticationStartupResolutionUseCase>(),
        splashVideoPlayer: serviceLocator<SplashVideoPlayer>(),
      ),
    );
  }
}

Future<void> initializeSplashVideoPlayer({required GetIt serviceLocator}) =>
    serviceLocator<SplashVideoPlayer>().initialize();

Future<void> disposeSplashVideoPlayer({required GetIt serviceLocator}) =>
    serviceLocator<SplashVideoPlayer>().dispose();
