import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
  Either<Failure, dynamic> getLoggedInPreference();

  Either<Failure, dynamic> getRememberMePreference();

  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value});

  Future<Either<Failure, Unit>> saveRememberMePreference({required bool value});

  Future<Either<Failure, String>> getRememberedRefreshToken();

  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeRememberedRefreshToken();

  Future<Either<Failure, String>> getActiveRefreshToken();

  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeActiveRefreshToken();
}
