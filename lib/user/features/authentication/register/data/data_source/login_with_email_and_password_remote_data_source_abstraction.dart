import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';

abstract class LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  Future<Either<AppError, LoginOrSignUpResultModel>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Unit>> deleteImage({
    required String fullPath,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Unit>> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
