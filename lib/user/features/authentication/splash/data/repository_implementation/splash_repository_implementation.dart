import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';
import 'package:shopping/user/features/authentication/splash/domain/repository_abstraction/splash_repository_abstraction.dart';

class SplashRepositoryImplementation implements SplashRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  SplashRepositoryImplementation({required this.localDataSourceAbstraction});

  @override
  Future<Either<Failure, SplashResolutionEntity>> resolveStartup() async {
    final Either<Failure, bool> onboardingResult;
    try {
      onboardingResult = localDataSourceAbstraction.getOnboardingComplete();
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (onboardingResult.isLeft()) {
      final Failure failure = onboardingResult.swap().getOrElse(() => throw StateError('Expected an onboarding preference failure'));
      return Right(SplashResolutionEntity(destination: SplashDestination.onBoarding, warning: failure));
    }

    final bool onboardingComplete = onboardingResult.getOrElse(() => false);
    if (!onboardingComplete) {
      return const Right(SplashResolutionEntity(destination: SplashDestination.onBoarding));
    }

    final Either<Failure, bool> loggedInResult;
    try {
      loggedInResult = localDataSourceAbstraction.getLoggedInSession();
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (loggedInResult.isLeft()) {
      final Failure failure = loggedInResult.swap().getOrElse(() => throw StateError('Expected a saved-session preference failure'));
      return Right(SplashResolutionEntity(destination: SplashDestination.register, warning: failure));
    }

    final bool isLoggedIn = loggedInResult.getOrElse(() => false);
    if (isLoggedIn) {
      return const Right(SplashResolutionEntity(destination: SplashDestination.home));
    }

    final Either<Failure, bool> rememberMeResult;
    try {
      rememberMeResult = localDataSourceAbstraction.getRememberMePreference();
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (rememberMeResult.isLeft()) {
      final Failure failure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference failure'));
      return Right(SplashResolutionEntity(destination: SplashDestination.register, warning: failure));
    }

    final bool wasRememberMe = rememberMeResult.getOrElse(() => false);
    if (wasRememberMe) {
      return const Right(SplashResolutionEntity(destination: SplashDestination.remindMe));
    }

    return const Right(SplashResolutionEntity(destination: SplashDestination.register));
  }
}
