import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/splash_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/session_management_repository_abstraction.dart';

class GetSplashResolutionUseCase {
  final SplashRepositoryAbstraction repositoryAbstraction;
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  GetSplashResolutionUseCase({
    required this.repositoryAbstraction,
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, SplashResolutionEntity>> call() async {
    final Either<Failure, bool> onboardingResult;
    onboardingResult = repositoryAbstraction.getOnboardingComplete();
    if (onboardingResult.isLeft()) {
      final Failure failure = onboardingResult.swap().getOrElse(
        () => throw StateError('Expected an onboarding preference failure'),
      );
      return Right(
        SplashResolutionEntity(
          destination: SplashDestination.onBoarding,
          warning: failure,
        ),
      );
    }
    if (!onboardingResult.getOrElse(() => false)) {
      return const Right(
        SplashResolutionEntity(destination: SplashDestination.onBoarding),
      );
    }

    final Either<Failure, SessionStatusEntity> sessionStatusResult;
    sessionStatusResult = await sessionManagementRepositoryAbstraction
        .getSessionStatus();
    if (sessionStatusResult.isLeft()) {
      final Failure failure = sessionStatusResult.swap().getOrElse(
        () => throw StateError('Expected a saved-session preference failure'),
      );
      return Right(
        SplashResolutionEntity(
          destination: SplashDestination.register,
          warning: failure,
        ),
      );
    }
    final SessionStatusEntity sessionStatus = sessionStatusResult.getOrElse(
      () => throw StateError('Expected the saved-session status'),
    );
    if (sessionStatus.isLoggedIn) {
      return const Right(
        SplashResolutionEntity(destination: SplashDestination.home),
      );
    }

    final Either<Failure, bool> rememberMeResult;
    rememberMeResult = await sessionManagementRepositoryAbstraction
        .getWasRememberMe();
    if (rememberMeResult.isLeft()) {
      final Failure failure = rememberMeResult.swap().getOrElse(
        () => throw StateError('Expected a Remember Me preference failure'),
      );
      return Right(
        SplashResolutionEntity(
          destination: SplashDestination.register,
          warning: failure,
        ),
      );
    }
    final SplashDestination destination =
        rememberMeResult.getOrElse(() => false)
        ? SplashDestination.rememberMe
        : SplashDestination.register;
    return Right(SplashResolutionEntity(destination: destination));
  }
}
