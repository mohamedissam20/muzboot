import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class SessionRepositoryAbstraction {
  Future<Either<Failure, Unit>> persistPreference({
    required bool rememberMe,
    required String refreshToken,
    String? accessToken,
  });
}
