import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

class LoginWithEmailAndPasswordRemoteDataSourceImplementation
    implements LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  LoginWithEmailAndPasswordRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  @override
  Future<Either<AppError, LoginOrSignUpResultModel>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "email": email,
      "password": password,
      "returnSecureToken": true,
    };

    final Either<AppError, Response> result = await dioHelper.postAppError(
      url:
          "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword",
      data: data,
      accessToken: NoAccessToken(),
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => return Left(FailureMapper.fromObject(failure)),
      (Response response) => LoginOrSignUpResultModel.fromJson(response.data),
    );
  }

  @override
  Future<Either<AppError, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.postAppError(
      url: 'https://identitytoolkit.googleapis.com/v1/accounts:delete',
      data: {'idToken': accessToken},
      accessToken: NoAccessToken(),
      queryParameters: {'key': SecureApiKeys.wepApiKey},
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => return Left(FailureMapper.fromObject(failure)),
      (_) => unit,
    );
  }

  @override
  Future<Either<AppError, Unit>> deleteImage({
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.deleteAppError(
      url:
          '${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath',
      accessToken: SpecialAccessToken(SecureApiKeys.supabaseKey),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => return Left(FailureMapper.fromObject(failure)),
      (_) => unit,
    );
  }

  @override
  Future<Either<AppError, Unit>> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.deleteAppError(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId',
      accessToken: SpecialAccessToken(accessToken),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => return Left(FailureMapper.fromObject(failure)),
      (_) => unit,
    );
  }
}
