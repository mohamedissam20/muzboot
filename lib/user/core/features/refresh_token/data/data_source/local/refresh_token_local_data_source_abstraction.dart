import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class RefreshTokenLocalDataSourceAbstraction {
  Future<Either<Failure, String>> getRememberedRefreshToken();

  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeRememberedRefreshToken();
}
