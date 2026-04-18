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
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    try {
      final LoginOrSignUpResultModel result = await remoteDataSourceAbstraction
          .loginWithEmailAndPassword(
            email: email,
            password: password,
            cancelToken: cancelToken,
          );

      return Right(
        LoginOrSignUpResultEntity(
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
          createdId: result.createdId,
        ),
      );
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.deleteAuthAccount(
        accessToken: accessToken,
        cancelToken: cancelToken,
      );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.deleteImage(
        fullPath: fullPath,
        cancelToken: cancelToken,
      );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.deleteDocument(
        accessToken: accessToken,
        userId: userId,
        cancelToken: cancelToken,
      );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
