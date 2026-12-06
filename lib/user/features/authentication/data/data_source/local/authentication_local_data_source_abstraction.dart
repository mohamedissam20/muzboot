import 'package:dartz/dartz.dart';

import '../../../../../core/failures/failure.dart';

abstract class AuthenticationLocalDataSourceAbstraction {}

abstract class PreferencesController extends AuthenticationLocalDataSourceAbstraction {
  Either<Failure, dynamic> getLoggedInPreference();

  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value});

  Either<Failure, dynamic> getRememberMePreference();

  Future<Either<Failure, Unit>> saveRememberMePreference({required bool value});

  Future<Either<Failure, Unit>> removeRememberMePreference();
}

abstract class RememberedRefreshTokenController extends AuthenticationLocalDataSourceAbstraction {
  Future<Either<Failure, String>> getRememberedRefreshToken();

  Future<Either<Failure, Unit>> saveRememberedRefreshToken({required String refreshToken});

  Future<Either<Failure, Unit>> removeRememberedRefreshToken();
}

abstract class ActiveRefreshTokenController extends AuthenticationLocalDataSourceAbstraction {
  Future<Either<Failure, String>> getActiveRefreshToken();

  Future<Either<Failure, Unit>> saveActiveRefreshToken({required String refreshToken});

  Future<Either<Failure, Unit>> removeActiveRefreshToken();
}

abstract class LogoutController extends AuthenticationLocalDataSourceAbstraction {
  Future<Either<Failure, Unit>> logout();
  bool wasRememberMe();
}
