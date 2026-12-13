import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_logout_result_entity.dart';

abstract class AuthenticationRepositoryAbstraction {
  /// Resolves the startup destination. If a saved login is active, refreshes it
  /// and includes its user only when the destination is [AuthenticationStartupDestination.home].
  Future<Either<Failure, AuthenticationStartupResolutionEntity>>
  getAuthenticationStartupResolution({required CancelToken cancelToken});

  Future<Either<Failure, Unit>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String registrationAttemptId,
    required CancelToken cancelToken,
  });

  /// Always replaces the active session. When [rememberMe] is true, also replaces
  /// the saved refresh token and sets its preference; when false, leaves both alone.
  Future<Either<Failure, AuthenticationUserEntity>> signInWithEmailAndPassword({
    required String email,
    required String password,
    required bool rememberMe,
    required CancelToken cancelToken,
  });

  /// Creates a Supabase anonymous account and stores only its active session
  /// tokens for authenticated requests. It leaves Remember Me and local login
  /// preferences untouched.
  Future<Either<Failure, Unit>> signInAnonymously({
    required CancelToken cancelToken,
  });

  /// Verifies a newly registered email, persists its active session, and returns
  /// the verified user. If no Remember Me account is marked, this session also
  /// becomes the saved one.
  Future<Either<Failure, AuthenticationUserEntity>> verifyEmailOtp({
    required String email,
    required String token,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> resendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> sendPasswordRecoveryEmail({
    required String email,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SessionEntity>> verifyPasswordRecoveryOtp({
    required String email,
    required String token,
    required CancelToken cancelToken,
  });

  /// Updates the password, then clears the temporary recovery session while
  /// preserving the separately saved Remember Me session.
  Future<Either<Failure, AuthenticationUserEntity>> resetPassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, String>> getAccessToken();

  /// Reads and rotates the refresh token belonging to the current active session.
  Future<Either<Failure, SessionEntity>> refreshCurrentSession({
    required CancelToken cancelToken,
  });

  /// Reads and rotates the separately saved refresh token without activating that account.
  Future<Either<Failure, SessionEntity>> refreshRememberedSession({
    required CancelToken cancelToken,
  });

  /// Promotes a previously refreshed saved session to the active application
  /// session and returns its user for Home navigation.
  Future<Either<Failure, AuthenticationUserEntity>> activateSavedAccount({
    required SessionEntity session,
  });

  Future<Either<Failure, RemoveSavedAccountResultEntity>> removeSavedAccount();

  Future<Either<Failure, SessionLogoutResultEntity>> logout({
    required CancelToken cancelToken,
  });
}
