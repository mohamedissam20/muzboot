import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class FirebaseSharedHelper {
  final DioHelper dioHelper;

  const FirebaseSharedHelper({required this.dioHelper});

  Future<Either<AppError, Response>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
    required Uint8List data,
  }) async {
    return await dioHelper.postAppError(
      url:
          "${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath",
      options: Options(
        headers: {
          "Content-Type":
              lookupMimeType(image.path) ?? "application/octet-stream",
          "Authorization": 'Bearer ${SecureApiKeys.supabaseKey}',
        },
      ),
      data: Stream.fromIterable([data]),
      cancelToken: cancelToken,
      accessToken: NoAccessToken(),
    );
  }

  Future<Either<AppError, Response>> fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }

  Future<Either<AppError, Response>> fetchOffer({
    required String partition,
    required String brand,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partition/$brand/${ServerEndPoints.offersCollection}/$offerId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
