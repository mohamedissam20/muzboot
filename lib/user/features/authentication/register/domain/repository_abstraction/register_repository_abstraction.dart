import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

abstract class RegisterRepositoryAbstraction {
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> cleanupOrphanedAuthAccount({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> persistPreference({
    required bool rememberMe,
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> persistGuestSession();
}
