import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/splash/data/repository_implementation/splash_repository_implementation.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/splash_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_video_player.dart';

const String splashLocalDataSourceInstanceName = 'splashLocalDataSource';

void registerSplashFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator.registerLazySingleton<LocalDataSourceAbstraction>(
    () => LocalDataSourceImplementation(
      cacheHelper: serviceLocator<CacheHelper>(),
    ),
    instanceName: splashLocalDataSourceInstanceName,
  );

  serviceLocator.registerLazySingleton<SplashRepositoryAbstraction>(
    () => SplashRepositoryImplementation(
      localDataSourceAbstraction: serviceLocator<LocalDataSourceAbstraction>(
        instanceName: splashLocalDataSourceInstanceName,
      ),
    ),
  );

  serviceLocator.registerLazySingleton<GetSplashResolutionUseCase>(
    () => GetSplashResolutionUseCase(
      splashRepositoryAbstraction:
          serviceLocator<SplashRepositoryAbstraction>(),
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<SplashVideoPlayer>(
    SplashVideoPlayer.new,
    dispose: (SplashVideoPlayer splashVideoPlayer) =>
        splashVideoPlayer.dispose(),
  );

  serviceLocator.registerFactory<SplashCubit>(
    () => SplashCubit(
      getSplashResolutionUseCase: serviceLocator<GetSplashResolutionUseCase>(),
      splashVideoPlayer: serviceLocator<SplashVideoPlayer>(),
    ),
  );
}

Future<void> initializeSplashVideoPlayer({required GetIt serviceLocator}) =>
    serviceLocator<SplashVideoPlayer>().initialize();

Future<void> disposeSplashVideoPlayer({required GetIt serviceLocator}) =>
    serviceLocator<SplashVideoPlayer>().dispose();
