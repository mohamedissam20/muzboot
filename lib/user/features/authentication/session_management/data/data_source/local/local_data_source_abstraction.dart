import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, String>> getSavedRefreshToken();

  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeSavedRefreshToken();

  Either<Failure, bool> getWasRememberMe();

  Either<Failure, bool> getSessionLoggedIn();

  Future<Either<Failure, Unit>> setWasRememberMe({required bool wasRememberMe});

  Future<Either<Failure, Unit>> setSessionLoggedIn({required bool isLoggedIn});
}
