import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

class LoginWithEmailAndPasswordRemoteDataSourceImplementation
    implements LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  LoginWithEmailAndPasswordRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  @override
  Future<Either<AppError, Response>> loginWithEmailAndPassword({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.postAppError(
      url:
          "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword",
      data: data,
      accessToken: NoAccessToken(),
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.postAppError(
      url: 'https://identitytoolkit.googleapis.com/v1/accounts:delete',
      data: {'idToken': accessToken},
      accessToken: NoAccessToken(),
      queryParameters: {'key': SecureApiKeys.wepApiKey},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.deleteAppError(
      url:
          '${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath',
      accessToken: SpecialAccessToken(SecureApiKeys.supabaseKey),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.deleteAppError(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId',
      accessToken: SpecialAccessToken(accessToken),
      cancelToken: cancelToken,
    );
  }
}
