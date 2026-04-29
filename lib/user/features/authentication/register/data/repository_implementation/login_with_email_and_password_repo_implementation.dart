import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';

class LoginWithEmailAndPasswordRepoImplementation
    implements LoginWithEmailAndPasswordRepoAbstraction {
  final LoginWithEmailAndPasswordRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  LoginWithEmailAndPasswordRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction
          .loginWithEmailAndPassword(
            email: email,
            password: password,
            cancelToken: cancelToken,
          );
    return result.fold(
      (error) => Left(error),
      (result) => Right(LoginOrSignUpResultEntity(
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
          createdId: result.createdId,
        ),),
    );
  }

  @override
  Future<Either<AppError, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    return await remoteDataSourceAbstraction.deleteAuthAccount(
        accessToken: accessToken,
        cancelToken: cancelToken,
      );
  }

  @override
  Future<Either<AppError, Unit>> deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    return await remoteDataSourceAbstraction.deleteImage(
        fullPath: fullPath,
        cancelToken: cancelToken,
      );
  }

  @override
  Future<Either<AppError, Unit>> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await remoteDataSourceAbstraction.deleteDocument(
        accessToken: accessToken,
        userId: userId,
        cancelToken: cancelToken,
      );
  }
}
