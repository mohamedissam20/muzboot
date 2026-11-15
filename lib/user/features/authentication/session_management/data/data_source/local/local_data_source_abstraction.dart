import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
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

  Either<Failure, dynamic> getWasRememberMe();

  Either<Failure, dynamic> getSessionLoggedIn();

  Future<Either<Failure, Unit>> setWasRememberMe({required bool wasRememberMe});

  Future<Either<Failure, Unit>> setSessionLoggedIn({required bool isLoggedIn});
}
