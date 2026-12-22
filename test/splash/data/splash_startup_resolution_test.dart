import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_token/data/repository_implementation/refresh_token_repository_implementation.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failures.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';
import 'package:shopping/user/modules/splash/domain/entities/splash_startup_resolution_entity.dart';
import 'package:shopping/user/modules/splash/domain/repository_abstraction/splash_repository_abstraction.dart';
import 'package:shopping/user/modules/splash/domain/use_cases/get_splash_startup_resolution_use_case.dart';

import '../../core/features/refresh_token/refresh_token_test_fakes.dart';

class FakeSplashRepository implements SplashRepositoryAbstraction {
  final List<String> calls = <String>[];
  bool onboardingComplete = true;
  Failure? onboardingFailure;

  @override
  Either<Failure, bool> getOnboardingComplete() {
    calls.add('getOnboardingComplete');
    final Failure? failure = onboardingFailure;
    if (failure != null) {
      return Left(failure);
    }
    return Right(onboardingComplete);
  }
}

void main() {
  late RefreshTokenLocalDataSourceFake localDataSource;
  late RefreshTokenRemoteDataSourceFake remoteDataSource;
  late FakeRefreshTokenCacheHelper cacheHelper;
  late FakeRefreshTokenSecureStorageHelper secureStorageHelper;
  late RefreshTokenRepositoryAbstraction refreshTokenRepository;
  late FakeSplashRepository splashRepository;
  late GetSplashStartupResolutionUseCase startupResolutionUseCase;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    localDataSource = RefreshTokenLocalDataSourceFake();
    cacheHelper = FakeRefreshTokenCacheHelper(
      sharedPreferences: preferences,
      localDataSource: localDataSource,
    );
    secureStorageHelper = FakeRefreshTokenSecureStorageHelper(
      localDataSource: localDataSource,
    );
    remoteDataSource = RefreshTokenRemoteDataSourceFake();
    refreshTokenRepository = RefreshTokenRepositoryImplementation(
      cacheHelper: cacheHelper,
      secureStorageHelper: secureStorageHelper,
      localDataSourceAbstraction: localDataSource,
      remoteDataSourceAbstraction: remoteDataSource,
    );
    splashRepository = FakeSplashRepository();
    startupResolutionUseCase = GetSplashStartupResolutionUseCase(
      splashRepositoryAbstraction: splashRepository,
      refreshTokenRepositoryAbstraction: refreshTokenRepository,
    );
  });
  group('startup resolution', () {
    test(
      'onboarding takes precedence and short-circuits other local reads',
      () async {
        splashRepository.onboardingComplete = false;

        final result = await startupResolutionUseCase.call(
          cancelToken: CancelToken(),
        );

        expect(
          result
              .getOrElse(() => throw StateError('Expected startup resolution'))
              .destination,
          SplashStartupDestination.onboarding,
        );
        expect(splashRepository.calls, <String>['getOnboardingComplete']);
        expect(localDataSource.calls, isEmpty);
      },
    );

    test('an authenticated local session refreshes its stored token and carries its user home', () async {
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'active-refresh';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'active-refresh';

      final Either<Failure, SplashStartupResolutionEntity> result =
          await startupResolutionUseCase.call(cancelToken: CancelToken());
      final SplashStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(resolution.destination, SplashStartupDestination.basicInfo);
      expect(resolution.user?.id, 'test-user-id');
      expect(localDataSource.calls, contains('getActiveRefreshToken'));
      expect(remoteDataSource.calls.single.method, 'refreshSession');
      expect(localDataSource.accessToken, 'test-access-token');
      expect(localDataSource.activeRefreshToken, 'test-refresh-token');
      expect(localDataSource.rememberedRefreshToken, 'test-refresh-token');
      expect(
        localDataSource.calls,
        isNot(contains('getAccessTokenPreference')),
      );
      expect(localDataSource.calls, isNot(contains('getRememberMePreference')));
    });

    test(
      'a temporary refresh failure keeps the active session for retry',
      () async {
        final Failure failure = refreshTokenTestFailure(
          'refresh service is temporarily unavailable',
        );
        localDataSource.loggedIn = true;
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'active-refresh';
        remoteDataSource.responseResults['refreshSession'] = Left(failure);

        final Either<Failure, SplashStartupResolutionEntity> result =
            await startupResolutionUseCase.call(cancelToken: CancelToken());

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected refresh failure'),
          ),
          same(failure),
        );
        expect(localDataSource.accessToken, 'active-access');
        expect(localDataSource.activeRefreshToken, 'active-refresh');
        expect(localDataSource.loggedIn, isTrue);
      },
    );

    test(
      'an expired active session falls back to a different remembered account',
      () async {
        final RefreshTokenInvalidFailure failure = RefreshTokenInvalidFailure(
          message: 'The current session expired',
          code: 'refresh_token_not_found',
          rawError: StateError('Refresh token expired'),
          stackTrace: StackTrace.current,
        );
        localDataSource.loggedIn = true;
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'expired-active-refresh';
        localDataSource.rememberMe = true;
        localDataSource.rememberedRefreshToken = 'different-saved-refresh';
        remoteDataSource.responseResults['refreshSession'] = Left(failure);

        final Either<Failure, SplashStartupResolutionEntity> result =
            await startupResolutionUseCase.call(cancelToken: CancelToken());
        final SplashStartupResolutionEntity resolution = result.getOrElse(
          () => throw StateError('Expected startup resolution'),
        );

        expect(
          resolution.destination,
          SplashStartupDestination.rememberedAccount,
        );
        expect(resolution.warning, same(failure));
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.loggedIn, isFalse);
        expect(
          localDataSource.rememberedRefreshToken,
          'different-saved-refresh',
        );
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test('an expired remembered session falls back to register without a home user', () async {
      final RefreshTokenInvalidFailure failure = RefreshTokenInvalidFailure(
        message: 'The remembered session expired',
        code: 'refresh_token_not_found',
        rawError: StateError('Refresh token expired'),
        stackTrace: StackTrace.current,
      );
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.activeRefreshToken = 'remembered-refresh';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'remembered-refresh';
      remoteDataSource.responseResults['refreshSession'] = Left(failure);

      final Either<Failure, SplashStartupResolutionEntity> result =
          await startupResolutionUseCase.call(cancelToken: CancelToken());
      final SplashStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(resolution.destination, SplashStartupDestination.register);
      expect(resolution.user, isNull);
      expect(resolution.warning, isA<RememberedAccountSessionRemovedFailure>());
      expect(
        (resolution.warning as RememberedAccountSessionRemovedFailure).rawError,
        same(failure),
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
      expect(localDataSource.loggedIn, isFalse);
    });

    test('logged-out startup clears a temporary active session but preserves Remember Me', () async {
      localDataSource.loggedIn = false;
      localDataSource.accessToken = 'temporary-access';
      localDataSource.activeRefreshToken = 'temporary-refresh';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final result = await startupResolutionUseCase.call(
        cancelToken: CancelToken(),
      );

      expect(
        result
            .getOrElse(() => throw StateError('Expected startup resolution'))
            .destination,
        SplashStartupDestination.rememberedAccount,
      );
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
      expect(localDataSource.rememberMe, isTrue);
    });

    test(
      'logged-out startup without a saved account routes to register',
      () async {
        localDataSource.loggedIn = false;

        final result = await startupResolutionUseCase.call(
          cancelToken: CancelToken(),
        );

        expect(
          result
              .getOrElse(() => throw StateError('Expected startup resolution'))
              .destination,
          SplashStartupDestination.register,
        );
        expect(localDataSource.calls, contains('logout'));
      },
    );

    test('startup surfaces incomplete active-session cleanup', () async {
      final Failure failure = refreshTokenTestFailure(
        'active refresh token could not be removed',
      );
      localDataSource.failures['removeActiveRefreshToken'] = failure;
      localDataSource.accessToken = 'temporary-access';
      localDataSource.activeRefreshToken = 'temporary-refresh';

      final Either<Failure, SplashStartupResolutionEntity> result =
          await startupResolutionUseCase.call(cancelToken: CancelToken());
      final SplashStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(resolution.destination, SplashStartupDestination.register);
      expect(resolution.warning, same(failure));
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, 'temporary-refresh');
      expect(localDataSource.loggedIn, isFalse);
    });

    test('logged-in preference with a missing token clears the broken session and falls back', () async {
      localDataSource.loggedIn = true;
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final result = await startupResolutionUseCase.call(
        cancelToken: CancelToken(),
      );
      final SplashStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(
        resolution.destination,
        SplashStartupDestination.rememberedAccount,
      );
      expect(resolution.warning, isA<CacheKeyNotFoundFailure>());
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
    });

    test('logged-in startup rejects a missing active refresh token', () async {
      localDataSource.loggedIn = true;
      localDataSource.accessToken = 'active-access';
      localDataSource.rememberMe = true;
      localDataSource.rememberedRefreshToken = 'saved-refresh';

      final Either<Failure, SplashStartupResolutionEntity> result =
          await startupResolutionUseCase.call(cancelToken: CancelToken());
      final SplashStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(
        resolution.destination,
        SplashStartupDestination.rememberedAccount,
      );
      expect(resolution.warning, isA<CacheKeyNotFoundFailure>());
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.loggedIn, isFalse);
      expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
    });

    test('preference failures are surfaced as warnings without losing the fallback route', () async {
      final Failure failure = refreshTokenTestFailure('onboarding read failed');
      splashRepository.onboardingFailure = failure;

      final result = await startupResolutionUseCase.call(
        cancelToken: CancelToken(),
      );
      final SplashStartupResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected startup resolution'),
      );

      expect(resolution.destination, SplashStartupDestination.onboarding);
      expect(resolution.warning, same(failure));
    });
  });
}
