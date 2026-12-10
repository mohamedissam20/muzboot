import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class AuthenticationLocalDataSourceAbstraction {
  Either<Failure, bool> getOnboardingComplete();

  Either<Failure, bool> getLoggedInPreference();

  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value});

  /// Reads whether a saved account exists; it is not the current checkbox value.
  Either<Failure, bool> getRememberMePreference();

  /// Stores the saved-account marker used by startup and logout routing.
  Future<Either<Failure, Unit>> saveRememberMePreference({required bool value});

  Future<Either<Failure, Unit>> removeRememberMePreference();

  Future<Either<Failure, String>> getRememberedRefreshToken();

  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeRememberedRefreshToken();

  Future<Either<Failure, String>> getAccessTokenPreference();

  Future<Either<Failure, Unit>> saveAccessTokenPreference({
    required String accessToken,
  });

  Future<Either<Failure, Unit>> removeAccessTokenPreference();

  Future<Either<Failure, String>> getActiveRefreshToken();

  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeActiveRefreshToken();

  /// Clears the active session while preserving the saved account.
  Future<Either<Failure, Unit>> logout();
}
