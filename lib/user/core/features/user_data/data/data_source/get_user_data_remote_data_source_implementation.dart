import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/storage_path_encoding.dart';

import 'get_user_data_remote_data_source_abstraction.dart';

class GetUserDataRemoteDataSourceImplementation
    extends GetUserDataRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final String supabasePublishableKey;

  GetUserDataRemoteDataSourceImplementation({
    required this.dioHelper,
    this.supabasePublishableKey = SecureApiKeys.supabasePublishableKey,
  });

  @override
  Future<Either<Failure, Response>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      return await dioHelper.get(
        url:
            'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}',
        accessToken: SpecialAccessToken(accessToken),
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Response>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      return await dioHelper.get(
        url:
            'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId',
        accessToken: SpecialAccessToken(accessToken),
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      return await dioHelper.post(
        url: 'https://identitytoolkit.googleapis.com/v1/accounts:delete',
        data: {'idToken': accessToken},
        accessToken: NoAccessToken(),
        queryParameters: {'key': SecureApiKeys.wepApiKey},
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Response>> deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    if (supabasePublishableKey.isEmpty) {
      return Left(missingSupabasePublicKeyFailure());
    }
    if (accessToken.trim().isEmpty) {
      return Left(missingStorageAccessTokenFailure());
    }

    try {
      return await dioHelper.delete(
        url:
            '${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/${encodeStorageObjectPath(fullPath)}',
        accessToken: SpecialAccessToken(accessToken),
        options: Options(headers: {'apikey': supabasePublishableKey}),
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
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
      return Left(missingSupabasePublicKeyFailure());
    }
    if (accessToken.trim().isEmpty) {
      return Left(missingStorageAccessTokenFailure());
    }

    try {
      return await dioHelper.post(
        url:
            '${ServerEndPoints.supabaseUrl}/storage/v1/object/list/${ServerEndPoints.supabaseBucketName}',
        data: {'prefix': folderPath, 'limit': limit, 'offset': offset},
        accessToken: SpecialAccessToken(accessToken),
        options: Options(headers: {'apikey': supabasePublishableKey}),
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  UnknownFailure missingSupabasePublicKeyFailure() => UnknownFailure(
    message: 'Supabase public key is not configured',
    rawError: StateError('SUPABASE_PUBLISHABLE_KEY is missing'),
    stackTrace: StackTrace.current,
  );

  UnknownFailure missingStorageAccessTokenFailure() => UnknownFailure(
    message: 'Authenticated storage access is not available',
    rawError: StateError('Firebase ID token is missing'),
    stackTrace: StackTrace.current,
  );
}
