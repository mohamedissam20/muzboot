import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/splash_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';
import 'package:shopping/user/features/authentication/splash/feature_dependency_injection.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/features/authentication/splash/presentation/controller/splash_video_player.dart';

import 'splash_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('registers Splash dependencies with host provided services', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final GetIt serviceLocator = GetIt.asNewInstance();
    serviceLocator.registerSingleton<CacheHelper>(
      CacheHelper(sharedPreferences: preferences),
    );
    serviceLocator.registerSingleton<SessionManagementRepositoryAbstraction>(
      FakeSessionManagementRepository(),
    );

    registerSplashFeatureDependencies(serviceLocator: serviceLocator);

    expect(
      serviceLocator.isRegistered<LocalDataSourceAbstraction>(
        instanceName: splashLocalDataSourceInstanceName,
      ),
      isTrue,
    );
    expect(serviceLocator.isRegistered<SplashRepositoryAbstraction>(), isTrue);
    expect(serviceLocator.isRegistered<GetSplashResolutionUseCase>(), isTrue);
    expect(serviceLocator.isRegistered<SplashVideoPlayer>(), isTrue);
    expect(serviceLocator.isRegistered<SplashCubit>(), isTrue);

    final Either<Failure, SplashResolutionEntity> result = await serviceLocator
        .get<GetSplashResolutionUseCase>()
        .call();
    expect(
      result,
      const Right(
        SplashResolutionEntity(destination: SplashDestination.onBoarding),
      ),
    );

    await serviceLocator.reset();
  });
}
