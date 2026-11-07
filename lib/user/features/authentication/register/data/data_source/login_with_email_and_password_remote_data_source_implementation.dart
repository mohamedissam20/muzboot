import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/storage_path_encoding.dart';

class LoginWithEmailAndPasswordRemoteDataSourceImplementation
    implements LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final String supabasePublishableKey;

  LoginWithEmailAndPasswordRemoteDataSourceImplementation({
    required this.dioHelper,
    this.supabasePublishableKey = SecureApiKeys.supabasePublishableKey,
  });

  @override
  Future<Either<Failure, Response>> loginWithEmailAndPassword({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url:
          "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword",
      data: data,
      accessToken: NoAccessToken(),
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url: 'https://identitytoolkit.googleapis.com/v1/accounts:delete',
      data: {'idToken': accessToken},
      accessToken: NoAccessToken(),
      queryParameters: {'key': SecureApiKeys.wepApiKey},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    if (supabasePublishableKey.isEmpty) {
      return Left(_missingSupabasePublicKeyFailure());
    }
    if (accessToken.trim().isEmpty) {
      return Left(_missingStorageAccessTokenFailure());
    }

    return await dioHelper.delete(
      url:
          '${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/${encodeStorageObjectPath(fullPath)}',
      accessToken: SpecialAccessToken(accessToken),
      options: Options(headers: {'apikey': supabasePublishableKey}),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> listImageFolderContents({
    required String folderPath,
    required int limit,
    required int offset,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    if (supabasePublishableKey.isEmpty) {
      return Left(_missingSupabasePublicKeyFailure());
    }
    if (accessToken.trim().isEmpty) {
      return Left(_missingStorageAccessTokenFailure());
    }

    return dioHelper.post(
      url:
          '${ServerEndPoints.supabaseUrl}/storage/v1/object/list/${ServerEndPoints.supabaseBucketName}',
      data: {'prefix': folderPath, 'limit': limit, 'offset': offset},
      accessToken: SpecialAccessToken(accessToken),
      options: Options(headers: {'apikey': supabasePublishableKey}),
      cancelToken: cancelToken,
    );
  }

  UnknownFailure _missingSupabasePublicKeyFailure() => UnknownFailure(
    message: 'Supabase public key is not configured',
    rawError: StateError('SUPABASE_PUBLISHABLE_KEY is missing'),
    stackTrace: StackTrace.current,
  );

  UnknownFailure _missingStorageAccessTokenFailure() => UnknownFailure(
    message: 'Authenticated storage access is not available',
    rawError: StateError('Firebase ID token is missing'),
    stackTrace: StackTrace.current,
  );
}
