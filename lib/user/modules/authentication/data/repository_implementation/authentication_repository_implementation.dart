import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failures.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failure_mapper.dart';
import 'package:shopping/user/modules/authentication/data/data_source/local/authentication_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/authentication/data/data_source/remote/authentication_remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/authentication/data/models/authentication_user_model.dart';
import 'package:shopping/user/modules/authentication/data/models/session_model.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class AuthenticationRepositoryImplementation implements AuthenticationRepositoryAbstraction {
  final AuthenticationLocalDataSourceAbstraction localDataSourceAbstraction;
  final AuthenticationRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  AuthenticationRepositoryImplementation({required this.localDataSourceAbstraction, required this.remoteDataSourceAbstraction});

  Future<Failure?> clearRememberedAccount() async {
    Failure? cleanupFailure;

    final Either<Failure, Unit> rememberedRefreshTokenRemovalResult = await localDataSourceAbstraction.removeRememberedRefreshToken();
    if (rememberedRefreshTokenRemovalResult.isLeft()) {
      cleanupFailure = rememberedRefreshTokenRemovalResult.swap().getOrElse(() => throw StateError('Expected a remembered-token cleanup failure'));
    }

    final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
    if (cleanupFailure == null && activeSessionCleanupResult.isLeft()) {
      cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an active-session cleanup failure'));
    }

    if (cleanupFailure != null) {
      return cleanupFailure;
    }

    final Either<Failure, String> rememberedRefreshTokenVerificationResult = await localDataSourceAbstraction.getRememberedRefreshToken();
    if (rememberedRefreshTokenVerificationResult.isRight()) {
      return CacheWriteFailure(message: 'The saved account refresh token could not be cleared from this device.', rawError: StateError('The remembered refresh token is still available after deletion'), stackTrace: StackTrace.current);
    }

    final Failure rememberedRefreshTokenVerificationFailure = rememberedRefreshTokenVerificationResult.swap().getOrElse(() => throw StateError('Expected a remembered-token verification failure'));
    if (rememberedRefreshTokenVerificationFailure is! CacheKeyNotFoundFailure) {
      return rememberedRefreshTokenVerificationFailure;
    }

    final Either<Failure, Unit> rememberMePreferenceSaveResult = await localDataSourceAbstraction.saveRememberMePreference(value: false);
    if (rememberMePreferenceSaveResult.isLeft()) {
      return rememberMePreferenceSaveResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference cleanup failure'));
    }

    final Either<Failure, bool> rememberMePreferenceVerificationResult = localDataSourceAbstraction.getRememberMePreference();
    if (rememberMePreferenceVerificationResult.isLeft()) {
      return rememberMePreferenceVerificationResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference verification failure'));
    }

    final bool isRememberMeStillEnabled = rememberMePreferenceVerificationResult.getOrElse(() => throw StateError('Expected the Remember Me preference'));
    if (isRememberMeStillEnabled) {
      return CacheWriteFailure(message: 'The saved account preference could not be cleared from this device.', rawError: StateError('Remember Me is still enabled after cleanup'), stackTrace: StackTrace.current);
    }

    return null;
  }

  @override
  Future<Either<Failure, AuthenticationStartupResolutionEntity>> getAuthenticationStartupResolution({required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Authentication startup was cancelled before it started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, bool> onboardingResult = localDataSourceAbstraction.getOnboardingComplete();

    if (onboardingResult.isLeft()) {
      final Failure failure = onboardingResult.swap().getOrElse(() => throw StateError('Expected an onboarding preference failure'));
      return Right(AuthenticationStartupResolutionEntity(destination: AuthenticationStartupDestination.onboarding, warning: failure));
    }

    final bool isOnboardingComplete = onboardingResult.getOrElse(() => throw StateError('Expected the onboarding preference'));
    if (!isOnboardingComplete) {
      return const Right(AuthenticationStartupResolutionEntity(destination: AuthenticationStartupDestination.onboarding));
    }

    final Either<Failure, bool> loggedInResult = localDataSourceAbstraction.getLoggedInPreference();

    if (loggedInResult.isLeft()) {
      final Failure loggedInFailure = loggedInResult.swap().getOrElse(() => throw StateError('Expected a logged-in preference failure'));
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
      final Either<Failure, bool> rememberMeResult = localDataSourceAbstraction.getRememberMePreference();
      final bool hasSavedAccount = rememberMeResult.isRight() && rememberMeResult.getOrElse(() => false);
      Failure warning = loggedInFailure;

      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an active-session cleanup failure'));
        warning = CacheWriteFailure(message: 'The saved login state could not be read, and the current session could not be fully cleared.', rawError: <String, Object?>{'loggedInPreferenceFailure': loggedInFailure, 'cleanupFailure': cleanupFailure}, stackTrace: loggedInFailure.stackTrace ?? StackTrace.current);
      }

      return Right(AuthenticationStartupResolutionEntity(destination: hasSavedAccount ? AuthenticationStartupDestination.rememberedAccount : AuthenticationStartupDestination.register, warning: warning));
    }

    final bool isLoggedIn = loggedInResult.getOrElse(() => throw StateError('Expected the logged-in preference'));
    if (isLoggedIn) {
      final Either<Failure, SessionEntity> refreshedSessionResult = await refreshCurrentSession(cancelToken: cancelToken);

      if (refreshedSessionResult.isRight()) {
        final SessionEntity session = refreshedSessionResult.getOrElse(() => throw StateError('Expected a refreshed current session'));
        return Right(AuthenticationStartupResolutionEntity(destination: AuthenticationStartupDestination.home, authenticationUserEntity: session.user));
      }

      final Failure activeSessionFailure = refreshedSessionResult.swap().getOrElse(() => throw StateError('Expected a current-session refresh failure'));

      final bool hasTerminalRefreshFailure =
          AuthenticationFailureMapper.isTerminalRefreshFailure(
            activeSessionFailure,
          );
      final bool hasInvalidStoredToken =
          activeSessionFailure is CacheKeyNotFoundFailure ||
          activeSessionFailure is CacheCorruptedFailure;

      if (!hasTerminalRefreshFailure && !hasInvalidStoredToken) {
        return Left(activeSessionFailure);
      }

      final Either<Failure, Unit> activeSessionCleanupResult =
          hasTerminalRefreshFailure
          ? const Right(unit)
          : await localDataSourceAbstraction.logout();
      final Either<Failure, bool> rememberMeResult = localDataSourceAbstraction.getRememberMePreference();
      final bool hasSavedAccount = rememberMeResult.isRight() && rememberMeResult.getOrElse(() => false);
      final bool savedSessionCleanupIsPending =
          hasTerminalRefreshFailure &&
          activeSessionFailure is CacheWriteFailure;
      Failure? warning = savedSessionCleanupIsPending
          ? null
          : activeSessionFailure;

      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected cleanup of an invalid active session'));
        warning = CacheWriteFailure(message: 'The stored session is invalid, and its local tokens could not be fully cleared.', rawError: <String, Object?>{'sessionFailure': activeSessionFailure, 'cleanupFailure': cleanupFailure}, stackTrace: activeSessionFailure.stackTrace ?? StackTrace.current);
      }

      return Right(
        AuthenticationStartupResolutionEntity(
          destination: savedSessionCleanupIsPending || !hasSavedAccount
              ? AuthenticationStartupDestination.register
              : AuthenticationStartupDestination.rememberedAccount,
          warning: warning,
        ),
      );
    }

    final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
    final Either<Failure, bool> rememberMeResult = localDataSourceAbstraction.getRememberMePreference();

    if (rememberMeResult.isLeft()) {
      final Failure rememberMeFailure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a saved-account preference failure'));
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected logged-out session cleanup failure'));
        return Right(
          AuthenticationStartupResolutionEntity(
            destination: AuthenticationStartupDestination.register,
            warning: CacheWriteFailure(message: 'The current session was logged out, but its local tokens could not be fully cleared.', rawError: <String, Object?>{'rememberMeReadFailure': rememberMeFailure, 'cleanupFailure': cleanupFailure}, stackTrace: rememberMeFailure.stackTrace ?? StackTrace.current),
          ),
        );
      }

      return Right(AuthenticationStartupResolutionEntity(destination: AuthenticationStartupDestination.register, warning: rememberMeFailure));
    }

    final bool hasSavedAccount = rememberMeResult.getOrElse(() => throw StateError('Expected the saved-account preference'));
    final AuthenticationStartupDestination destination = hasSavedAccount ? AuthenticationStartupDestination.rememberedAccount : AuthenticationStartupDestination.register;
    if (activeSessionCleanupResult.isLeft()) {
      final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected logged-out session cleanup failure'));
      return Right(AuthenticationStartupResolutionEntity(destination: destination, warning: cleanupFailure));
    }

    return Right(AuthenticationStartupResolutionEntity(destination: destination));
  }

  @override
  Future<Either<Failure, Unit>> signUpWithEmailAndPassword({required String email, required String password, required String registrationAttemptId, required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Account creation was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> signUpResult = await remoteDataSourceAbstraction.createAccount(email: email, password: password, registrationAttemptId: registrationAttemptId, cancelToken: cancelToken);

    if (signUpResult.isLeft()) {
      return Left(signUpResult.swap().getOrElse(() => throw StateError('Expected an account-creation failure')));
    }

    final Response response = signUpResult.getOrElse(() => throw StateError('Expected an account-creation response'));

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication sign-up response must be an object');
      }

      final Object? nestedUser = responseData['user'];
      final Object userData = nestedUser ?? responseData;
      if (userData is! Map) {
        throw const FormatException('Authentication sign-up response has an invalid user object');
      }

      final Map<String, dynamic> userJson = Map<String, dynamic>.from(userData);
      final Object? userId = userJson['id'];
      if (userId is! String || userId.trim().isEmpty) {
        throw const FormatException(
          'Authentication sign-up response has no valid user id',
        );
      }
      return const Right(unit);
    } catch (error, stackTrace) {
      return Left(InvalidResponseFailure(message: 'Authentication returned an invalid account-creation response', rawError: error, stackTrace: stackTrace));
    }
  }

  @override
  Future<Either<Failure, AuthenticationUserEntity>> signInWithEmailAndPassword({required String email, required String password, required bool rememberMe, required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Sign-in was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> signInResult = await remoteDataSourceAbstraction.login(email: email, password: password, cancelToken: cancelToken);

    if (signInResult.isLeft()) {
      final Failure failure = signInResult.swap().getOrElse(() => throw StateError('Expected a sign-in failure'));
      final String normalizedCode = failure.code?.trim().toLowerCase() ?? '';

      if (normalizedCode == 'email_not_confirmed') {
        return Left(EmailNotVerifiedFailure(message: 'Verify your email address before signing in.', code: failure.code, rawError: failure.rawError ?? failure, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(failure);
    }

    final Response response = signInResult.getOrElse(() => throw StateError('Expected a sign-in response'));
    late final SessionModel sessionModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication sign-in response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      return Left(InvalidResponseFailure(message: 'Authentication returned an invalid sign-in session', rawError: error, stackTrace: stackTrace));
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Sign-in was cancelled before the session could be saved', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final SessionEntity session = sessionModel.toEntity();
    Failure? persistenceFailure;

    final Either<Failure, Unit> accessTokenSaveResult = await localDataSourceAbstraction.saveAccessTokenPreference(accessToken: session.accessToken);
    if (accessTokenSaveResult.isLeft()) {
      persistenceFailure = accessTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an access-token storage failure'));
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> activeRefreshTokenSaveResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: session.refreshToken);
      if (activeRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = activeRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token storage failure'));
      }
    }

    if (persistenceFailure == null && rememberMe) {
      final Either<Failure, Unit> rememberedRefreshTokenSaveResult = await localDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: session.refreshToken);
      if (rememberedRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = rememberedRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a Remember Me refresh-token storage failure'));
      }
    }

    if (persistenceFailure == null && rememberMe) {
      final Either<Failure, Unit> rememberedPreferenceResult = await localDataSourceAbstraction.saveRememberMePreference(value: true);
      if (rememberedPreferenceResult.isLeft()) {
        persistenceFailure = rememberedPreferenceResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference failure'));
        Failure? rememberedAccountCleanupFailure;
        final Either<Failure, Unit> rememberedTokenRemovalResult = await localDataSourceAbstraction.removeRememberedRefreshToken();
        if (rememberedTokenRemovalResult.isLeft()) {
          rememberedAccountCleanupFailure = rememberedTokenRemovalResult.swap().getOrElse(() => throw StateError('Expected cleanup of an unmarked remembered token'));
        }

        final Either<Failure, Unit> rememberedPreferenceRemovalResult = await localDataSourceAbstraction.removeRememberMePreference();
        rememberedAccountCleanupFailure ??= rememberedPreferenceRemovalResult.isLeft() ? rememberedPreferenceRemovalResult.swap().getOrElse(() => throw StateError('Expected cleanup of a failed Remember Me preference')) : null;

        if (rememberedAccountCleanupFailure != null) {
          persistenceFailure = CacheWriteFailure(message: 'The Remember Me preference could not be saved, and the incomplete saved account could not be fully cleared.', rawError: <String, Object?>{'preferenceFailure': persistenceFailure, 'cleanupFailure': rememberedAccountCleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current);
        }
      }
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> loggedInPreferenceResult = await localDataSourceAbstraction.saveLoggedInPreference(value: true);
      if (loggedInPreferenceResult.isLeft()) {
        persistenceFailure = loggedInPreferenceResult.swap().getOrElse(() => throw StateError('Expected a logged-in preference failure'));
      }
    }

    if (persistenceFailure != null) {
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an active-session cleanup failure'));
        return Left(CacheWriteFailure(message: 'Sign-in could not save the current session, and its cleanup was incomplete.', rawError: <String, Object?>{'signInFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
      }

      return Left(persistenceFailure);
    }

    return Right(session.user);
  }

  @override
  Future<Either<Failure, Unit>> signInAnonymously({required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Guest sign-in was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> signInResult = await remoteDataSourceAbstraction.signInAnonymously(cancelToken: cancelToken);

    if (signInResult.isLeft()) {
      return Left(signInResult.swap().getOrElse(() => throw StateError('Expected a guest sign-in failure')));
    }

    final Response response = signInResult.getOrElse(() => throw StateError('Expected a guest sign-in response'));
    late final SessionModel sessionModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication guest sign-in response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      return Left(InvalidResponseFailure(message: 'Authentication returned an invalid guest session', rawError: error, stackTrace: stackTrace));
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Guest sign-in was cancelled before the session could be saved', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final SessionEntity session = sessionModel.toEntity();
    Failure? persistenceFailure;

    final Either<Failure, Unit> accessTokenSaveResult = await localDataSourceAbstraction.saveAccessTokenPreference(accessToken: session.accessToken);
    if (accessTokenSaveResult.isLeft()) {
      persistenceFailure = accessTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an access-token storage failure'));
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> activeRefreshTokenSaveResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: session.refreshToken);
      if (activeRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = activeRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token storage failure'));
      }
    }

    if (persistenceFailure == null && cancelToken.isCancelled) {
      persistenceFailure = CancelledRequestFailure(message: 'Guest sign-in was cancelled while the session was being saved', rawError: cancelToken, stackTrace: StackTrace.current);
    }

    if (persistenceFailure != null) {
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a guest-session cleanup failure'));
        return Left(CacheWriteFailure(message: 'Guest sign-in could not save the session, and local cleanup was incomplete.', rawError: <String, Object?>{'guestSignInFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
      }

      return Left(persistenceFailure);
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, AuthenticationUserEntity>> verifyEmailOtp({required String email, required String token, required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Email verification was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> verifyOtpResult = await remoteDataSourceAbstraction.verifyOtp(email: email, otp: token, type: 'signup', cancelToken: cancelToken);

    if (verifyOtpResult.isLeft()) {
      return Left(verifyOtpResult.swap().getOrElse(() => throw StateError('Expected an email-verification failure')));
    }

    final Response response = verifyOtpResult.getOrElse(() => throw StateError('Expected an email-verification response'));
    late final SessionModel sessionModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication email-verification response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      return Left(InvalidResponseFailure(message: 'Authentication returned an invalid verified session', rawError: error, stackTrace: stackTrace));
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Email verification was cancelled before the session could be saved', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, bool> rememberedPreferenceResult = localDataSourceAbstraction.getRememberMePreference();
    if (rememberedPreferenceResult.isLeft()) {
      return Left(rememberedPreferenceResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference result')));
    }

    final bool hasRememberedAccount = rememberedPreferenceResult.getOrElse(() => throw StateError('Expected a Remember Me preference'));
    final SessionEntity session = sessionModel.toEntity();
    Failure? persistenceFailure;

    final Either<Failure, Unit> accessTokenSaveResult = await localDataSourceAbstraction.saveAccessTokenPreference(accessToken: session.accessToken);
    if (accessTokenSaveResult.isLeft()) {
      persistenceFailure = accessTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an access-token storage failure'));
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> activeRefreshTokenSaveResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: session.refreshToken);
      if (activeRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = activeRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token storage failure'));
      }
    }

    if (persistenceFailure == null && !hasRememberedAccount) {
      final Either<Failure, Unit> rememberedRefreshTokenSaveResult = await localDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: session.refreshToken);
      if (rememberedRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = rememberedRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a Remember Me refresh-token storage failure'));
      }
    }

    if (persistenceFailure == null && !hasRememberedAccount) {
      final Either<Failure, Unit> rememberedAccountMarkerResult = await localDataSourceAbstraction.saveRememberMePreference(value: true);
      if (rememberedAccountMarkerResult.isLeft()) {
        persistenceFailure = rememberedAccountMarkerResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference failure'));
        Failure? rememberedAccountCleanupFailure;
        final Either<Failure, Unit> rememberedTokenRemovalResult = await localDataSourceAbstraction.removeRememberedRefreshToken();
        if (rememberedTokenRemovalResult.isLeft()) {
          rememberedAccountCleanupFailure = rememberedTokenRemovalResult.swap().getOrElse(() => throw StateError('Expected cleanup of an unmarked remembered token'));
        }

        final Either<Failure, Unit> rememberedPreferenceRemovalResult = await localDataSourceAbstraction.removeRememberMePreference();
        rememberedAccountCleanupFailure ??= rememberedPreferenceRemovalResult.isLeft() ? rememberedPreferenceRemovalResult.swap().getOrElse(() => throw StateError('Expected cleanup of a failed Remember Me preference')) : null;

        if (rememberedAccountCleanupFailure != null) {
          persistenceFailure = CacheWriteFailure(message: 'The new saved account could not be marked, and its incomplete saved data could not be fully cleared.', rawError: <String, Object?>{'preferenceFailure': persistenceFailure, 'cleanupFailure': rememberedAccountCleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current);
        }
      }
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> loggedInPreferenceResult = await localDataSourceAbstraction.saveLoggedInPreference(value: true);
      if (loggedInPreferenceResult.isLeft()) {
        persistenceFailure = loggedInPreferenceResult.swap().getOrElse(() => throw StateError('Expected a logged-in preference failure'));
      }
    }

    if (persistenceFailure != null) {
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a verified-session cleanup failure'));
        return Left(CacheWriteFailure(message: 'Email verification succeeded, but session storage failed and local cleanup was incomplete.', rawError: <String, Object?>{'sessionStorageFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
      }

      return Left(persistenceFailure);
    }

    return Right(session.user);
  }

  @override
  Future<Either<Failure, Unit>> resendEmailVerification({required String email, required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Email verification resend was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> resendResult = await remoteDataSourceAbstraction.resendSignupConfirmation(email: email, cancelToken: cancelToken);

    if (resendResult.isLeft()) {
      return Left(resendResult.swap().getOrElse(() => throw StateError('Expected an email-verification resend failure')));
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordRecoveryEmail({required String email, required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Password recovery email was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> recoveryEmailResult = await remoteDataSourceAbstraction.requestPasswordRecovery(email: email, cancelToken: cancelToken);

    if (recoveryEmailResult.isLeft()) {
      return Left(recoveryEmailResult.swap().getOrElse(() => throw StateError('Expected a password-recovery request failure')));
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, SessionEntity>> verifyPasswordRecoveryOtp({required String email, required String token, required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Password-recovery verification was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> verifyOtpResult = await remoteDataSourceAbstraction.verifyOtp(email: email, otp: token, type: 'recovery', cancelToken: cancelToken);

    if (verifyOtpResult.isLeft()) {
      return Left(verifyOtpResult.swap().getOrElse(() => throw StateError('Expected a password-recovery verification failure')));
    }

    final Response response = verifyOtpResult.getOrElse(() => throw StateError('Expected a password-recovery verification response'));
    late final SessionModel sessionModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication password-recovery response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      return Left(InvalidResponseFailure(message: 'Authentication returned an invalid password-recovery session', rawError: error, stackTrace: stackTrace));
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Password-recovery verification was cancelled before the session could be saved', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final SessionEntity session = sessionModel.toEntity();
    Failure? persistenceFailure;

    final Either<Failure, Unit> accessTokenSaveResult = await localDataSourceAbstraction.saveAccessTokenPreference(accessToken: session.accessToken);
    if (accessTokenSaveResult.isLeft()) {
      persistenceFailure = accessTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an access-token storage failure'));
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> activeRefreshTokenSaveResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: session.refreshToken);
      if (activeRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = activeRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token storage failure'));
      }
    }

    if (persistenceFailure == null && cancelToken.isCancelled) {
      persistenceFailure = CancelledRequestFailure(message: 'Password-recovery verification was cancelled while the session was being saved', rawError: cancelToken, stackTrace: StackTrace.current);
    }

    if (persistenceFailure != null) {
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a password-recovery session cleanup failure'));
        return Left(CacheWriteFailure(message: 'Password-recovery verification succeeded, but saving its session failed and cleanup was incomplete.', rawError: <String, Object?>{'sessionStorageFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
      }

      return Left(persistenceFailure);
    }

    return Right(session);
  }

  @override
  Future<Either<Failure, AuthenticationUserEntity>> resetPassword({required String password, required String accessToken, required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Password reset was cancelled before the request started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> resetPasswordResult = await remoteDataSourceAbstraction.resetPassword(password: password, accessToken: accessToken, cancelToken: cancelToken);

    if (resetPasswordResult.isLeft()) {
      return Left(resetPasswordResult.swap().getOrElse(() => throw StateError('Expected a password-reset failure')));
    }

    final Response response = resetPasswordResult.getOrElse(() => throw StateError('Expected a password-reset response'));

    // هنا بنعمل local logout عشان منعملش عمليتين مسح الtokens ال هم الaccess و refresh فبنعمل دا وعارف كمان اننا بنعمل isLoggedOut ب true معاهم بس معلش بقا هنعمل اي
    final Either<Failure, Unit> recoverySessionCleanupResult = await localDataSourceAbstraction.logout();
    if (recoverySessionCleanupResult.isLeft()) {
      final Failure failure = recoverySessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a password-recovery session cleanup failure after password reset'));
      return Left(CacheWriteFailure(message: 'The password was reset, but its access token and refresh token could not be fully removed from this device.', rawError: failure, stackTrace: failure.stackTrace ?? StackTrace.current));
    }

    late final AuthenticationUserModel userModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication password-reset response must be an object');
      }
      userModel = AuthenticationUserModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      return Left(InvalidResponseFailure(message: 'Authentication returned an invalid password-reset user', rawError: error, stackTrace: stackTrace));
    }

    return Right(userModel.toEntity());
  }

  @override
  Future<Either<Failure, String>> getAccessToken() async {
    final Either<Failure, String> accessTokenResult = await localDataSourceAbstraction.getAccessTokenPreference();

    if (accessTokenResult.isLeft()) {
      return Left(accessTokenResult.swap().getOrElse(() => throw StateError('Expected an access-token read failure')));
    }

    final String accessToken = accessTokenResult.getOrElse(() => throw StateError('Expected a stored access token'));
    if (accessToken.trim().isEmpty) {
      final FormatException error = FormatException('The stored access token is empty');
      return Left(CacheCorruptedFailure(message: 'The stored access token is empty or invalid.', rawError: error, stackTrace: StackTrace.current));
    }

    return Right(accessToken.trim());
  }

  @override
  Future<Either<Failure, SessionEntity>> refreshCurrentSession({required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Session refresh was cancelled before it started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, String> activeRefreshTokenResult = await localDataSourceAbstraction.getActiveRefreshToken();
    if (activeRefreshTokenResult.isLeft()) {
      return Left(activeRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token read failure')));
    }

    final String activeRefreshToken = activeRefreshTokenResult.getOrElse(() => throw StateError('Expected a stored active refresh token'));
    if (activeRefreshToken.trim().isEmpty) {
      final FormatException error = FormatException('The stored refresh token is empty');
      return Left(CacheCorruptedFailure(message: 'The current session refresh token is empty or invalid.', rawError: error, stackTrace: StackTrace.current));
    }

    bool activeSessionIsRemembered = false;
    final Either<Failure, String> rememberedRefreshTokenResult = await localDataSourceAbstraction.getRememberedRefreshToken();

    if (rememberedRefreshTokenResult.isLeft()) {
      final Failure failure = rememberedRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-refresh-token read failure'));
      if (failure is! CacheKeyNotFoundFailure) {
        return Left(failure);
      }
    } else {
      final String rememberedRefreshToken = rememberedRefreshTokenResult.getOrElse(() => throw StateError('Expected a saved refresh token'));
      activeSessionIsRemembered = activeRefreshToken.trim() == rememberedRefreshToken.trim();
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Session refresh was cancelled before the server request', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> refreshResult = await remoteDataSourceAbstraction.refreshSession(refreshToken: activeRefreshToken.trim(), cancelToken: cancelToken);

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(() => throw StateError('Expected a current-session refresh failure'));

      if (failure is RefreshTokenInvalidFailure) {
        Failure? cleanupFailure;

        if (activeSessionIsRemembered) {
          cleanupFailure = await clearRememberedAccount();
        } else {
          final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
          if (activeSessionCleanupResult.isLeft()) {
            cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an invalid-session cleanup failure'));
          }
        }

        if (cleanupFailure != null) {
          return Left(CacheWriteFailure(message: 'The current session expired, and its local session data could not be fully cleared.', rawError: <String, Object?>{'refreshFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
        }

        if (activeSessionIsRemembered) {
          return Left(
            RememberedAccountSessionRemovedFailure(
              code: failure.code,
              rawError: failure,
              stackTrace: failure.stackTrace ?? StackTrace.current,
            ),
          );
        }
      }

      return Left(failure);
    }

    final Response response = refreshResult.getOrElse(() => throw StateError('Expected a current-session refresh response'));
    late final SessionModel sessionModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Authentication session-refresh response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      final InvalidResponseFailure failure = InvalidResponseFailure(message: 'Authentication returned an invalid refreshed session', rawError: error, stackTrace: stackTrace);
      Failure? cleanupFailure;

      if (activeSessionIsRemembered) {
        cleanupFailure = await clearRememberedAccount();
      } else {
        final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
        if (activeSessionCleanupResult.isLeft()) {
          cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a malformed-session cleanup failure'));
        }
      }

      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The server refreshed the session, but its response was invalid and local session data could not be fully cleared.', rawError: <String, Object?>{'sessionFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(failure);
    }

    final SessionEntity session = sessionModel.toEntity();
    Failure? persistenceFailure;

    if (activeSessionIsRemembered) {
      final Either<Failure, Unit> rememberedRefreshTokenSaveResult = await localDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: session.refreshToken);
      if (rememberedRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = rememberedRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a rotated remembered-token storage failure'));
        final Failure? cleanupFailure = await clearRememberedAccount();

        if (cleanupFailure != null) {
          return Left(CacheWriteFailure(message: 'The session token was rotated, but it could not be saved and the stale local session data could not be fully cleared.', rawError: <String, Object?>{'tokenStorageFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
        }

        return Left(persistenceFailure);
      }
    }

    final Either<Failure, Unit> accessTokenSaveResult = await localDataSourceAbstraction.saveAccessTokenPreference(accessToken: session.accessToken);
    if (accessTokenSaveResult.isLeft()) {
      persistenceFailure = accessTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a refreshed access-token storage failure'));
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> activeRefreshTokenSaveResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: session.refreshToken);
      if (activeRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = activeRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a rotated refresh-token storage failure'));
      }
    }

    if (persistenceFailure != null) {
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected a refreshed-session cleanup failure'));
        return Left(CacheWriteFailure(message: 'The server refreshed the session, but the new tokens could not be fully stored or cleared.', rawError: <String, Object?>{'sessionStorageFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
      }

      return Left(persistenceFailure);
    }

    return Right(session);
  }

  @override
  Future<Either<Failure, SessionEntity>> refreshRememberedSession({required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Remembered-session refresh was cancelled before it started', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, String> rememberedRefreshTokenResult = await localDataSourceAbstraction.getRememberedRefreshToken();

    if (rememberedRefreshTokenResult.isLeft()) {
      final Failure failure = rememberedRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered-refresh-token read failure'));

      if (failure is! CacheKeyNotFoundFailure) {
        return Left(failure);
      }

      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account has no refresh token, and its saved-account data could not be fully cleared.', rawError: <String, Object?>{'missingTokenFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(
        RememberedAccountSessionRemovedFailure(
          code: failure.code,
          rawError: failure,
          stackTrace: failure.stackTrace ?? StackTrace.current,
        ),
      );
    }

    final String rememberedRefreshToken = rememberedRefreshTokenResult.getOrElse(() => throw StateError('Expected a saved refresh token'));

    if (rememberedRefreshToken.trim().isEmpty) {
      final FormatException error = FormatException('The remembered refresh token is empty');
      final CacheCorruptedFailure failure = CacheCorruptedFailure(message: 'The saved account refresh token is empty or invalid.', rawError: error, stackTrace: StackTrace.current);
      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account refresh token is invalid, and its saved-account data could not be fully cleared.', rawError: <String, Object?>{'tokenFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(
        RememberedAccountSessionRemovedFailure(
          code: failure.code,
          rawError: failure,
          stackTrace: failure.stackTrace ?? StackTrace.current,
        ),
      );
    }

    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(message: 'Remembered-session refresh was cancelled before the server request', rawError: cancelToken, stackTrace: StackTrace.current));
    }

    final Either<Failure, Response> refreshResult = await remoteDataSourceAbstraction.refreshSession(refreshToken: rememberedRefreshToken.trim(), cancelToken: cancelToken);

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(() => throw StateError('Expected a remembered-session refresh failure'));

      if (failure is RefreshTokenInvalidFailure) {
        final Failure? cleanupFailure = await clearRememberedAccount();
        if (cleanupFailure != null) {
          return Left(CacheWriteFailure(message: 'The saved account session expired, and its saved-account data could not be fully cleared.', rawError: <String, Object?>{'refreshFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
        }

        return Left(
          RememberedAccountSessionRemovedFailure(
            code: failure.code,
            rawError: failure,
            stackTrace: failure.stackTrace ?? StackTrace.current,
          ),
        );
      }

      return Left(failure);
    }

    final Response response = refreshResult.getOrElse(() => throw StateError('Expected a remembered-session refresh response'));
    late final SessionModel sessionModel;

    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Remembered-session refresh response must be an object');
      }
      sessionModel = SessionModel.fromJson(Map<String, dynamic>.from(responseData));
    } catch (error, stackTrace) {
      final InvalidResponseFailure failure = InvalidResponseFailure(message: 'Authentication returned an invalid refreshed saved-account session', rawError: error, stackTrace: stackTrace);
      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account token was rotated, but the response was invalid and its saved-account data could not be fully cleared.', rawError: <String, Object?>{'sessionFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(failure);
    }

    final SessionEntity session = sessionModel.toEntity();

    // The server may invalidate the old refresh token after rotating it. Save
    // the new saved-account token even if cancellation arrives after success.
    final Either<Failure, Unit> rememberedRefreshTokenSaveResult = await localDataSourceAbstraction.saveRememberedRefreshToken(refreshToken: session.refreshToken);

    if (rememberedRefreshTokenSaveResult.isLeft()) {
      final Failure failure = rememberedRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected a rotated remembered-token storage failure'));
      final Failure? cleanupFailure = await clearRememberedAccount();
      if (cleanupFailure != null) {
        return Left(CacheWriteFailure(message: 'The saved account token was rotated, but the new token could not be saved and its saved-account data could not be fully cleared.', rawError: <String, Object?>{'tokenStorageFailure': failure, 'cleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(failure);
    }

    return Right(session);
  }

  @override
  Future<Either<Failure, AuthenticationUserEntity>> activateSavedAccount({required SessionEntity session}) async {
    if (session.accessToken.trim().isEmpty || session.refreshToken.trim().isEmpty) {
      final FormatException error = FormatException('The saved account session has an empty token');
      return Left(CacheCorruptedFailure(message: 'The saved account session is missing a valid access or refresh token.', rawError: error, stackTrace: StackTrace.current));
    }

    Failure? persistenceFailure;

    final Either<Failure, Unit> accessTokenSaveResult = await localDataSourceAbstraction.saveAccessTokenPreference(accessToken: session.accessToken.trim());
    if (accessTokenSaveResult.isLeft()) {
      persistenceFailure = accessTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an activated access-token storage failure'));
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> activeRefreshTokenSaveResult = await localDataSourceAbstraction.saveActiveRefreshToken(refreshToken: session.refreshToken.trim());
      if (activeRefreshTokenSaveResult.isLeft()) {
        persistenceFailure = activeRefreshTokenSaveResult.swap().getOrElse(() => throw StateError('Expected an activated refresh-token storage failure'));
      }
    }

    if (persistenceFailure == null) {
      final Either<Failure, Unit> loggedInPreferenceResult = await localDataSourceAbstraction.saveLoggedInPreference(value: true);
      if (loggedInPreferenceResult.isLeft()) {
        persistenceFailure = loggedInPreferenceResult.swap().getOrElse(() => throw StateError('Expected an activated logged-in preference failure'));
      }
    }

    if (persistenceFailure != null) {
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an activated-session cleanup failure'));
        return Left(CacheWriteFailure(message: 'The saved account could not be activated, and its partially stored active session could not be fully cleared.', rawError: <String, Object?>{'activationFailure': persistenceFailure, 'cleanupFailure': cleanupFailure}, stackTrace: persistenceFailure.stackTrace ?? StackTrace.current));
      }

      return Left(persistenceFailure);
    }

    return Right(session.user);
  }

  @override
  Future<Either<Failure, RemoveSavedAccountResultEntity>> removeSavedAccount() async {
    Failure? savedAccountRemovalFailure;

    final Either<Failure, Unit> rememberedRefreshTokenRemovalResult = await localDataSourceAbstraction.removeRememberedRefreshToken();
    if (rememberedRefreshTokenRemovalResult.isLeft()) {
      savedAccountRemovalFailure = rememberedRefreshTokenRemovalResult.swap().getOrElse(() => throw StateError('Expected a saved-account refresh-token removal failure'));
    }

    final Either<Failure, Unit> rememberMePreferenceRemovalResult = await localDataSourceAbstraction.removeRememberMePreference();
    if (savedAccountRemovalFailure == null && rememberMePreferenceRemovalResult.isLeft()) {
      savedAccountRemovalFailure = rememberMePreferenceRemovalResult.swap().getOrElse(() => throw StateError('Expected a saved-account preference removal failure'));
    }

    if (savedAccountRemovalFailure != null) {
      return Right(RemoveSavedAccountResultEntity(savedAccountRemoved: false, savedAccountRemovalFailure: savedAccountRemovalFailure));
    }

    final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();
    if (activeSessionCleanupResult.isLeft()) {
      return Right(RemoveSavedAccountResultEntity(savedAccountRemoved: true, sessionCleanupFailure: activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an active-session cleanup failure after saved-account removal'))));
    }

    return const Right(RemoveSavedAccountResultEntity(savedAccountRemoved: true));
  }

  @override
  Future<Either<Failure, SessionLogoutResultEntity>> logout({required CancelToken cancelToken}) async {
    final Either<Failure, bool> rememberMePreferenceResult = localDataSourceAbstraction.getRememberMePreference();

    if (rememberMePreferenceResult.isLeft()) {
      final Failure failure = rememberMePreferenceResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference read failure'));
      final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();

      if (activeSessionCleanupResult.isLeft()) {
        final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected active-session cleanup after the Remember Me read failed'));
        return Left(CacheWriteFailure(message: 'The Remember Me state could not be read, and the active session could not be fully cleared.', rawError: <String, Object?>{'rememberMeReadFailure': failure, 'sessionCleanupFailure': cleanupFailure}, stackTrace: failure.stackTrace ?? StackTrace.current));
      }

      return Left(failure);
    }

    final bool wasRememberMe = rememberMePreferenceResult.getOrElse(() => throw StateError('Expected the Remember Me preference'));
    bool shouldRevokeRemoteSession = false;
    Failure? sessionReadFailure;

    final Either<Failure, String> activeRefreshTokenResult = await localDataSourceAbstraction.getActiveRefreshToken();

    if (activeRefreshTokenResult.isLeft()) {
      final Failure failure = activeRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected an active refresh-token read failure'));
      if (failure is CacheKeyNotFoundFailure) {
        shouldRevokeRemoteSession = !wasRememberMe;
      } else {
        sessionReadFailure = failure;
      }
    } else {
      final String activeRefreshToken = activeRefreshTokenResult.getOrElse(() => throw StateError('Expected an active refresh token'));

      if (activeRefreshToken.trim().isEmpty) {
        shouldRevokeRemoteSession = !wasRememberMe;
      } else if (!wasRememberMe) {
        shouldRevokeRemoteSession = true;
      } else {
        final Either<Failure, String> rememberedRefreshTokenResult = await localDataSourceAbstraction.getRememberedRefreshToken();

        if (rememberedRefreshTokenResult.isLeft()) {
          final Failure failure = rememberedRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected a remembered refresh-token read failure'));
          if (failure is CacheKeyNotFoundFailure) {
            shouldRevokeRemoteSession = true;
          } else {
            sessionReadFailure = failure;
          }
        } else {
          final String rememberedRefreshToken = rememberedRefreshTokenResult.getOrElse(() => throw StateError('Expected a saved refresh token'));
          shouldRevokeRemoteSession = activeRefreshToken.trim() != rememberedRefreshToken.trim();
        }
      }
    }

    Failure? remoteLogoutFailure;

    // Revoking the remote session also invalidates its refresh token. Skip it
    // when that token is the one retained for the saved account.
    if (shouldRevokeRemoteSession) {
      final Either<Failure, Unit> remoteLogoutResult = await remoteDataSourceAbstraction.logout(cancelToken: cancelToken);
      if (remoteLogoutResult.isLeft()) {
        remoteLogoutFailure = remoteLogoutResult.swap().getOrElse(() => throw StateError('Expected a remote sign-out failure'));
      }
    }

    final Either<Failure, Unit> activeSessionCleanupResult = await localDataSourceAbstraction.logout();

    if (activeSessionCleanupResult.isLeft()) {
      final Failure cleanupFailure = activeSessionCleanupResult.swap().getOrElse(() => throw StateError('Expected an active-session cleanup failure'));

      if (remoteLogoutFailure != null) {
        return Left(CacheWriteFailure(message: 'Remote sign-out failed, and the active session could not be fully cleared on this device.', rawError: <String, Object?>{'remoteLogoutFailure': remoteLogoutFailure, 'sessionCleanupFailure': cleanupFailure}, stackTrace: remoteLogoutFailure.stackTrace ?? StackTrace.current));
      }

      if (sessionReadFailure != null) {
        return Left(CacheWriteFailure(message: 'The active session could not be safely compared with the saved account, and its local data could not be fully cleared.', rawError: <String, Object?>{'sessionReadFailure': sessionReadFailure, 'sessionCleanupFailure': cleanupFailure}, stackTrace: sessionReadFailure.stackTrace ?? StackTrace.current));
      }

      return Right(SessionLogoutResultEntity(wasRememberMe: wasRememberMe, sessionCleanupFailure: cleanupFailure));
    }

    if (sessionReadFailure != null) {
      return Left(sessionReadFailure);
    }

    if (remoteLogoutFailure != null) {
      return Left(remoteLogoutFailure);
    }

    return Right(SessionLogoutResultEntity(wasRememberMe: wasRememberMe));
  }
}
