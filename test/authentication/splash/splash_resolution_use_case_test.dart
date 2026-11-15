import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/use_cases/get_splash_resolution_use_case.dart';

import 'splash_test_fakes.dart';

void main() {
  group('GetSplashResolutionUseCase', () {
    test(
      'routes to onboarding and skips session reads when incomplete',
      () async {
        final FakeSplashRepository splashRepository = FakeSplashRepository(
          result: const Right(false),
        );
        final FakeSessionManagementRepository sessionRepository =
            FakeSessionManagementRepository();
        final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
          repositoryAbstraction: splashRepository,
          sessionManagementRepositoryAbstraction: sessionRepository,
        );

        final Either<Failure, SplashResolutionEntity> result = await useCase
            .call();

        expect(
          result,
          const Right(
            SplashResolutionEntity(destination: SplashDestination.onBoarding),
          ),
        );
        expect(sessionRepository.sessionStatusCalls, 0);
        expect(sessionRepository.rememberMeCalls, 0);
      },
    );

    test('keeps onboarding visible and records its read warning', () async {
      final UnknownFailure failure = UnknownFailure(
        message: 'onboarding preference could not be read',
      );
      final FakeSplashRepository splashRepository = FakeSplashRepository(
        result: Left(failure),
      );
      final FakeSessionManagementRepository sessionRepository =
          FakeSessionManagementRepository();
      final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
        repositoryAbstraction: splashRepository,
        sessionManagementRepositoryAbstraction: sessionRepository,
      );

      final Either<Failure, SplashResolutionEntity> result = await useCase
          .call();
      final SplashResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected resolution'),
      );

      expect(resolution.destination, SplashDestination.onBoarding);
      expect(resolution.warning, same(failure));
      expect(sessionRepository.sessionStatusCalls, 0);
    });

    test(
      'routes a saved active session to Home without reading Remember Me',
      () async {
        final FakeSplashRepository splashRepository = FakeSplashRepository(
          result: const Right(true),
        );
        final FakeSessionManagementRepository sessionRepository =
            FakeSessionManagementRepository()
              ..sessionStatusCall = () async =>
                  const Right(SessionStatusEntity(isLoggedIn: true));
        final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
          repositoryAbstraction: splashRepository,
          sessionManagementRepositoryAbstraction: sessionRepository,
        );

        final Either<Failure, SplashResolutionEntity> result = await useCase
            .call();

        expect(
          result,
          const Right(
            SplashResolutionEntity(destination: SplashDestination.home),
          ),
        );
        expect(sessionRepository.sessionStatusCalls, 1);
        expect(sessionRepository.rememberMeCalls, 0);
      },
    );

    test('routes a logged-out user to Remember Me when enabled', () async {
      final FakeSplashRepository splashRepository = FakeSplashRepository(
        result: const Right(true),
      );
      final FakeSessionManagementRepository sessionRepository =
          FakeSessionManagementRepository()
            ..rememberMeCall = () async => const Right(true);
      final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
        repositoryAbstraction: splashRepository,
        sessionManagementRepositoryAbstraction: sessionRepository,
      );

      final Either<Failure, SplashResolutionEntity> result = await useCase
          .call();

      expect(
        result,
        const Right(
          SplashResolutionEntity(destination: SplashDestination.rememberMe),
        ),
      );
      expect(sessionRepository.sessionStatusCalls, 1);
      expect(sessionRepository.rememberMeCalls, 1);
    });

    test(
      'routes a logged-out user to Register when Remember Me is disabled',
      () async {
        final FakeSplashRepository splashRepository = FakeSplashRepository(
          result: const Right(true),
        );
        final FakeSessionManagementRepository sessionRepository =
            FakeSessionManagementRepository();
        final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
          repositoryAbstraction: splashRepository,
          sessionManagementRepositoryAbstraction: sessionRepository,
        );

        final Either<Failure, SplashResolutionEntity> result = await useCase
            .call();

        expect(
          result,
          const Right(
            SplashResolutionEntity(destination: SplashDestination.register),
          ),
        );
        expect(sessionRepository.sessionStatusCalls, 1);
        expect(sessionRepository.rememberMeCalls, 1);
      },
    );

    test('routes to Register with warning when session status fails', () async {
      final UnknownFailure failure = UnknownFailure(
        message: 'saved session could not be read',
      );
      final FakeSplashRepository splashRepository = FakeSplashRepository(
        result: const Right(true),
      );
      final FakeSessionManagementRepository sessionRepository =
          FakeSessionManagementRepository()
            ..sessionStatusCall = () async => Left(failure);
      final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
        repositoryAbstraction: splashRepository,
        sessionManagementRepositoryAbstraction: sessionRepository,
      );

      final Either<Failure, SplashResolutionEntity> result = await useCase
          .call();
      final SplashResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected resolution'),
      );

      expect(resolution.destination, SplashDestination.register);
      expect(resolution.warning, same(failure));
      expect(sessionRepository.rememberMeCalls, 0);
    });

    test(
      'routes to Register with warning when Remember Me read fails',
      () async {
        final UnknownFailure failure = UnknownFailure(
          message: 'Remember Me preference could not be read',
        );
        final FakeSplashRepository splashRepository = FakeSplashRepository(
          result: const Right(true),
        );
        final FakeSessionManagementRepository sessionRepository =
            FakeSessionManagementRepository()
              ..rememberMeCall = () async => Left(failure);
        final GetSplashResolutionUseCase useCase = GetSplashResolutionUseCase(
          repositoryAbstraction: splashRepository,
          sessionManagementRepositoryAbstraction: sessionRepository,
        );

        final Either<Failure, SplashResolutionEntity> result = await useCase
            .call();
        final SplashResolutionEntity resolution = result.getOrElse(
          () => throw StateError('Expected resolution'),
        );

        expect(resolution.destination, SplashDestination.register);
        expect(resolution.warning, same(failure));
        expect(sessionRepository.rememberMeCalls, 1);
      },
    );
  });
}
