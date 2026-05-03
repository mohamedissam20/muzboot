import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

class LoginWithEmailAndPasswordRepoImplementation implements LoginWithEmailAndPasswordRepoAbstraction {
  final LoginWithEmailAndPasswordRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  LoginWithEmailAndPasswordRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({required String email, required String password, required CancelToken cancelToken}) async {
    final Map<String, dynamic> data = {"email": email, "password": password, "returnSecureToken": true};

    final result = await remoteDataSourceAbstraction.loginWithEmailAndPassword(data: data, cancelToken: cancelToken);

    return result.fold((error) => Left(error), (response) => Right(LoginOrSignUpResultModel.fromJson(response.data).toEntity()));
  }

  Future<Either<Failure, Unit>> _deleteImage({required String accessToken, required String fullPath, required CancelToken cancelToken}) async {
    final result = await remoteDataSourceAbstraction.deleteImage(accessToken: accessToken, fullPath: fullPath, cancelToken: cancelToken);

    return result.fold(
      (error) {
        if (error is NotFoundFailure) {
          return Right(unit);
        }
        return Left(error);
      },
      (response) => Right(unit),
    );
  }

  Future<Either<Failure, Unit>> _deleteFakeAuthAccount({required String accessToken, required String userId, required CancelToken cancelToken}) async {
    final Either<Failure, Response> deleteFakeAuthAccountResult = await remoteDataSourceAbstraction.deleteAuthAccount(accessToken: accessToken, cancelToken: cancelToken);

    return deleteFakeAuthAccountResult.fold((error) async {
      return Left(error);
    }, (response) => Right(unit));
  }

  @override
  Future<Either<Failure, Unit>> loginWithoutDocument({required String accessToken, required String userId, required CancelToken cancelToken}) async {
    final result = await _deleteImage(accessToken: accessToken, fullPath: "${ServerEndPoints.userImageEndPoint}/$userId/${ServerEndPoints.userImageFolder}", cancelToken: cancelToken);
    return result.fold((error) => Left(error), (response) async {
      return _deleteFakeAuthAccount(accessToken: accessToken, userId: userId, cancelToken: cancelToken);
    });
  }
}
