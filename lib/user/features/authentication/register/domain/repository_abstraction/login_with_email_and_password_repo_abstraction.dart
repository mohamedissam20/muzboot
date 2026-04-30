import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

abstract class LoginWithEmailAndPasswordRepoAbstraction {
  Future<Either<AppError, LoginOrSignUpResultEntity>>
  loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Unit>> loginWithoutDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
