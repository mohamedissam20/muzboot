import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

abstract class LoginWithEmailAndPasswordRepoAbstraction {
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
