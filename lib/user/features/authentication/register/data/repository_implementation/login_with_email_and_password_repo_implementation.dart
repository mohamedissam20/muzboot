import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/firebase_failures/firebase_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

class LoginWithEmailAndPasswordRepoImplementation
    implements LoginWithEmailAndPasswordRepoAbstraction {
  final LoginWithEmailAndPasswordRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  LoginWithEmailAndPasswordRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, LoginOrSignUpResultEntity>>
  loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "email": email,
      "password": password,
      "returnSecureToken": true,
    };

    final result = await remoteDataSourceAbstraction.loginWithEmailAndPassword(
      data: data,
      cancelToken: cancelToken,
    );

    return result.fold(
      (error) => Left(error),
      (response) =>
          Right(LoginOrSignUpResultModel.fromJson(response.data).toEntity()),
    );
  }

  bool _isDocumentNotFoundError(AppError failure) {
    return failure is FirestoreNotFoundFailure || failure is NotFoundFailure;
  }

  Future<Either<AppError, Unit>> _deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.deleteImage(
      accessToken: accessToken,
      fullPath: fullPath,
      cancelToken: cancelToken,
    );

    return result.fold((error) {
      if (_isDocumentNotFoundError(error)) {
        return Right(unit);
      }
      return Left(error);
    }, (response) => Right(unit));
  }

  Future<Either<AppError, Unit>> _deleteUserImage({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final result = await _deleteImage(
      accessToken: accessToken,
      fullPath:
          "${ServerEndPoints.userImageEndPoint}/$userId/${ServerEndPoints.userImageFolder}",
      cancelToken: cancelToken,
    );
    return result.fold((error) => Left(error), (response) => Right(unit));
  }

  @override
  Future<Either<AppError, Unit>> loginWithoutDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> deleteFakeAuthAccountResult =
        await remoteDataSourceAbstraction.deleteAuthAccount(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return deleteFakeAuthAccountResult.fold(
      (error) async {
        if (_isDocumentNotFoundError(error)) {
          return _deleteUserImage(
            accessToken: accessToken,
            userId: userId,
            cancelToken: cancelToken,
          );
        }
        return Left(error);
      },
      (response) => _deleteUserImage(
        accessToken: accessToken,
        userId: userId,
        cancelToken: cancelToken,
      ),
    );
  }
}
