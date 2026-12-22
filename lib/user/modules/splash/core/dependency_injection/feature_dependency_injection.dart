import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/modules/splash/data/data_source/local/splash_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/splash/data/data_source/local/splash_local_data_source_implementation.dart';
import 'package:shopping/user/modules/splash/data/repository_implementation/splash_repository_implementation.dart';
import 'package:shopping/user/modules/splash/domain/repository_abstraction/splash_repository_abstraction.dart';
import 'package:shopping/user/modules/splash/domain/use_cases/get_splash_startup_resolution_use_case.dart';
import 'package:shopping/user/modules/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/modules/splash/presentation/controller/splash_video_player.dart';

void registerSplashFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<SplashVideoPlayer>()) {
    serviceLocator.registerLazySingleton<SplashVideoPlayer>(
      SplashVideoPlayer.new,
      dispose: (SplashVideoPlayer splashVideoPlayer) =>
          splashVideoPlayer.dispose(),
    );
  }

  if (!serviceLocator.isRegistered<SplashLocalDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<SplashLocalDataSourceAbstraction>(
      () => SplashLocalDataSourceImplementation(
        cacheHelper: serviceLocator<CacheHelper>(),
        secureStorageHelper: serviceLocator<SecureStorageHelper>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SplashRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<SplashRepositoryAbstraction>(
      () => SplashRepositoryImplementation(
        splashLocalDataSourceAbstraction:
            serviceLocator<SplashLocalDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<GetSplashStartupResolutionUseCase>()) {
    serviceLocator.registerLazySingleton<GetSplashStartupResolutionUseCase>(
      () => GetSplashStartupResolutionUseCase(
        splashRepositoryAbstraction:
            serviceLocator<SplashRepositoryAbstraction>(),
        refreshTokenRepositoryAbstraction:
            serviceLocator<RefreshTokenRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SplashCubit>()) {
    serviceLocator.registerFactory<SplashCubit>(
      () => SplashCubit(
        getSplashStartupResolutionUseCase:
            serviceLocator<GetSplashStartupResolutionUseCase>(),
        splashVideoPlayer: serviceLocator<SplashVideoPlayer>(),
      ),
    );
  }
}

Future<void> initializeSplashVideoPlayer({required GetIt serviceLocator}) =>
    serviceLocator<SplashVideoPlayer>().initialize();

Future<void> disposeSplashVideoPlayer({required GetIt serviceLocator}) =>
    serviceLocator<SplashVideoPlayer>().dispose();
