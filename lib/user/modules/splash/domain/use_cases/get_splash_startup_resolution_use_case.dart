import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failure_mapper.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failures.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';
import 'package:shopping/user/modules/splash/domain/entities/splash_startup_resolution_entity.dart';
import 'package:shopping/user/modules/splash/domain/repository_abstraction/splash_repository_abstraction.dart';

class GetSplashStartupResolutionUseCase {
  final SplashRepositoryAbstraction splashRepositoryAbstraction;
  final RefreshTokenRepositoryAbstraction refreshTokenRepositoryAbstraction;

  const GetSplashStartupResolutionUseCase({
    required this.splashRepositoryAbstraction,
    required this.refreshTokenRepositoryAbstraction,
  });

  Future<Either<Failure, SplashStartupResolutionEntity>> call({
    required CancelToken cancelToken,
  }) async {
    if (cancelToken.isCancelled) {
      return Left(
        CancelledRequestFailure(
          message: 'Startup resolution was cancelled before it started',
          rawError: cancelToken,
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, bool> onboardingResult = splashRepositoryAbstraction
        .getOnboardingComplete();
    if (onboardingResult.isLeft()) {
      final Failure failure = onboardingResult.swap().getOrElse(
        () => throw StateError('Expected an onboarding preference failure'),
      );
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.onboarding,
          warning: failure,
        ),
      );
    }

    final bool isOnboardingComplete = onboardingResult.getOrElse(
      () => throw StateError('Expected the onboarding preference'),
    );
    if (!isOnboardingComplete) {
      return const Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.onboarding,
        ),
      );
    }

    final Either<Failure, bool> loggedInPreferenceResult =
        splashRepositoryAbstraction.getLoggedInPreference();
    if (loggedInPreferenceResult.isLeft()) {
      final Failure failure = loggedInPreferenceResult.swap().getOrElse(
        () => throw StateError('Expected a logged-in preference failure'),
      );
      return resolveStartupAfterLoggedInPreferenceFailure(
        loggedInFailure: failure,
        cancelToken: cancelToken,
      );
    }

    final bool isLoggedIn = loggedInPreferenceResult.getOrElse(
      () => throw StateError('Expected the logged-in preference'),
    );
    if (isLoggedIn) {
      return resolveLoggedInStartupSession(cancelToken: cancelToken);
    }

    return resolveLoggedOutStartupSession(cancelToken: cancelToken);
  }

  Future<Either<Failure, SplashStartupResolutionEntity>>
  resolveStartupAfterLoggedInPreferenceFailure({
    required Failure loggedInFailure,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> activeSessionCleanupResult =
        await splashRepositoryAbstraction.clearActiveSession();
    final Either<Failure, bool> rememberMePreferenceResult =
        splashRepositoryAbstraction.getRememberMePreference();
    if (rememberMePreferenceResult.isLeft()) {
      final Failure rememberMeFailure = rememberMePreferenceResult
          .swap()
          .getOrElse(
            () => throw StateError('Expected a Remember Me preference failure'),
          );
      final Failure? cleanupFailure = activeSessionCleanupResult.isLeft()
          ? activeSessionCleanupResult.swap().getOrElse(
              () => throw StateError('Expected active-session cleanup failure'),
            )
          : null;
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.register,
          warning: cleanupFailure == null
              ? loggedInFailure
              : CacheWriteFailure(
                  message: 'The saved login state could not be read, and the current session could not be fully cleared.',
                  rawError: <String, Object?>{
                    'loggedInPreferenceFailure': loggedInFailure,
                    'rememberMePreferenceFailure': rememberMeFailure,
                    'cleanupFailure': cleanupFailure,
                  },
                  stackTrace: loggedInFailure.stackTrace ?? StackTrace.current,
                ),
        ),
      );
    }

    final bool hasRememberedAccount = rememberMePreferenceResult.getOrElse(
      () => throw StateError('Expected the Remember Me preference'),
    );
    if (!hasRememberedAccount) {
      final Failure? cleanupFailure = activeSessionCleanupResult.isLeft()
          ? activeSessionCleanupResult.swap().getOrElse(
              () => throw StateError('Expected active-session cleanup failure'),
            )
          : null;
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.register,
          warning: cleanupFailure ?? loggedInFailure,
        ),
      );
    }

    final Failure cleanupWarning = activeSessionCleanupResult.isLeft()
        ? activeSessionCleanupResult.swap().getOrElse(
            () => throw StateError('Expected active-session cleanup failure'),
          )
        : loggedInFailure;
    return resolveRememberedAccountStartup(
      cancelToken: cancelToken,
      warning: cleanupWarning,
    );
  }

  Future<Either<Failure, SplashStartupResolutionEntity>>
  resolveLoggedInStartupSession({required CancelToken cancelToken}) async {
    final Either<Failure, SessionEntity> currentSessionResult =
        await refreshTokenRepositoryAbstraction.refreshCurrentSession(
          cancelToken: cancelToken,
        );
    if (currentSessionResult.isRight()) {
      final SessionEntity session = currentSessionResult.getOrElse(
        () => throw StateError('Expected the current session'),
      );
      return Right(startupDestinationForSession(session));
    }

    final Failure currentSessionFailure = currentSessionResult.swap().getOrElse(
      () => throw StateError('Expected a current-session refresh failure'),
    );
    if (RefreshTokenFailureMapper.isRecoverableConnectionFailure(
      currentSessionFailure,
    )) {
      return const Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.sessionRecovery,
        ),
      );
    }
    if (!RefreshTokenFailureMapper.isStoredTokenUnavailableFailure(
      currentSessionFailure,
    )) {
      return Left(currentSessionFailure);
    }

    final Either<Failure, bool> rememberMePreferenceResult =
        splashRepositoryAbstraction.getRememberMePreference();
    if (rememberMePreferenceResult.isLeft()) {
      final Failure rememberMeFailure = rememberMePreferenceResult
          .swap()
          .getOrElse(
            () => throw StateError('Expected a Remember Me preference failure'),
          );
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.register,
          warning: rememberMeFailure,
        ),
      );
    }

    final bool hasRememberedAccount = rememberMePreferenceResult.getOrElse(
      () => throw StateError('Expected the Remember Me preference'),
    );
    if (!hasRememberedAccount) {
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.register,
          warning: currentSessionFailure,
        ),
      );
    }

    return resolveRememberedAccountStartup(
      cancelToken: cancelToken,
      warning: currentSessionFailure is CacheWriteFailure
          ? currentSessionFailure
          : null,
    );
  }

  Future<Either<Failure, SplashStartupResolutionEntity>>
  resolveLoggedOutStartupSession({required CancelToken cancelToken}) async {
    final Either<Failure, Unit> activeSessionCleanupResult =
        await splashRepositoryAbstraction.clearActiveSession();
    final Either<Failure, bool> rememberMePreferenceResult =
        splashRepositoryAbstraction.getRememberMePreference();
    if (rememberMePreferenceResult.isLeft()) {
      final Failure rememberMeFailure = rememberMePreferenceResult
          .swap()
          .getOrElse(
            () => throw StateError('Expected a Remember Me preference failure'),
          );
      final Failure? cleanupFailure = activeSessionCleanupResult.isLeft()
          ? activeSessionCleanupResult.swap().getOrElse(
              () => throw StateError(
                'Expected logged-out session cleanup failure',
              ),
            )
          : null;
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.register,
          warning: cleanupFailure ?? rememberMeFailure,
        ),
      );
    }

    final bool hasRememberedAccount = rememberMePreferenceResult.getOrElse(
      () => throw StateError('Expected the Remember Me preference'),
    );
    if (!hasRememberedAccount) {
      final Failure? cleanupFailure = activeSessionCleanupResult.isLeft()
          ? activeSessionCleanupResult.swap().getOrElse(
              () => throw StateError(
                'Expected logged-out session cleanup failure',
              ),
            )
          : null;
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.register,
          warning: cleanupFailure,
        ),
      );
    }

    final Failure? cleanupWarning = activeSessionCleanupResult.isLeft()
        ? activeSessionCleanupResult.swap().getOrElse(
            () =>
                throw StateError('Expected logged-out session cleanup failure'),
          )
        : null;
    return resolveRememberedAccountStartup(
      cancelToken: cancelToken,
      warning: cleanupWarning,
    );
  }

  Future<Either<Failure, SplashStartupResolutionEntity>>
  resolveRememberedAccountStartup({
    required CancelToken cancelToken,
    Failure? warning,
  }) async {
    final Either<Failure, SessionEntity> rememberedSessionResult =
        await refreshTokenRepositoryAbstraction.refreshRememberedSession(
          cancelToken: cancelToken,
        );
    if (rememberedSessionResult.isRight()) {
      final SessionEntity session = rememberedSessionResult.getOrElse(
        () => throw StateError('Expected the refreshed remembered session'),
      );
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.rememberedAccount,
          rememberedSession: session,
          warning: warning,
        ),
      );
    }

    final Failure failure = rememberedSessionResult.swap().getOrElse(
      () => throw StateError('Expected a remembered-session refresh failure'),
    );
    if (!isRememberedSessionUnavailableFailure(failure)) {
      return Right(
        SplashStartupResolutionEntity(
          destination: SplashStartupDestination.rememberedAccount,
          warning: warning ?? failure,
        ),
      );
    }

    return Right(
      SplashStartupResolutionEntity(
        destination: SplashStartupDestination.register,
        warning: RememberedAccountSessionRemovedFailure(
          code: failure.code,
          rawError: failure,
          stackTrace: failure.stackTrace ?? StackTrace.current,
        ),
      ),
    );
  }

  SplashStartupResolutionEntity startupDestinationForSession(
    SessionEntity session,
  ) {
    if (session.user.isAnonymous) {
      return SplashStartupResolutionEntity(
        destination: SplashStartupDestination.home,
        user: session.user,
      );
    }

    if (!session.user.remotePreferences.basicInfoSkipped) {
      return SplashStartupResolutionEntity(
        destination: SplashStartupDestination.basicInfo,
        user: session.user,
      );
    }

    if (!session.user.remotePreferences.atLeastOneLocationSkipped) {
      return SplashStartupResolutionEntity(
        destination: SplashStartupDestination.atLeastOneLocation,
        user: session.user,
      );
    }

    return SplashStartupResolutionEntity(
      destination: SplashStartupDestination.home,
      user: session.user,
    );
  }

  bool isRememberedSessionUnavailableFailure(Failure failure) {
    return RefreshTokenFailureMapper.isStoredTokenUnavailableFailure(failure) ||
        failure is CacheWriteFailure ||
        failure is InvalidResponseFailure;
  }
}
