import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class ApplicationLocalDataSourceAbstraction {
  Either<Failure, bool> getRememberMePreference();

  Future<Either<Failure, String>> getActiveRefreshToken();

  Future<Either<Failure, String>> getRememberedRefreshToken();

  Future<Either<Failure, Unit>> clearActiveSession();
}
