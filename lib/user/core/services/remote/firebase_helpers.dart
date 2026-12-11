import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/storage_path_encoding.dart';

class FirebaseSharedHelper {
  final DioHelper dioHelper;

  FirebaseSharedHelper({required this.dioHelper});

  Future<Either<Failure, Response>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
    required Uint8List data,
    required String accessToken,
  }) async {
    if (accessToken.trim().isEmpty) {
      return Left(
        UnknownFailure(
          message: 'Authenticated storage access is not available',
          rawError: StateError('Firebase ID token is missing'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    return await dioHelper.post(
      url:
          "${ServerEndPoints.supabaseBaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/${encodeStorageObjectPath(fullPath)}",
      options: Options(
        headers: {
          "Content-Type":
              lookupMimeType(image.path) ?? "application/octet-stream",
        },
      ),
      data: Stream.fromIterable([data]),
      cancelToken: cancelToken,
      jwt: JwtType.special,
      token: accessToken,
      apiKey: ApiKeyType.stored,
    );
  }

  Future<Either<Failure, Response>> deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    if (accessToken.trim().isEmpty) {
      return Left(storageAuthenticationFailure());
    }

    return dioHelper.delete(
      url:
          '${ServerEndPoints.supabaseBaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/${encodeStorageObjectPath(fullPath)}',
      cancelToken: cancelToken,
      jwt: JwtType.special,
      token: accessToken,
      apiKey: ApiKeyType.stored,
    );
  }

  UnknownFailure storageAuthenticationFailure() => UnknownFailure(
    message: 'Authenticated storage access is not available',
    rawError: StateError('Firebase ID token is missing'),
    stackTrace: StackTrace.current,
  );

  Future<Either<Failure, Response>> fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partition/${ServerEndPoints.brandsCollection}/$brand/${ServerEndPoints.categoriesCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }
}
