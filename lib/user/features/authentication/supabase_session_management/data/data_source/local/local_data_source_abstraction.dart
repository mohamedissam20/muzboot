import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, String?>> getRefreshToken();

  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeRefreshToken();
}
