import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class FirebaseSharedHelper {
  final DioHelper dioHelper;

  const FirebaseSharedHelper({required this.dioHelper});

  Future<Either<Failure, Response>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
    required Uint8List data,
  }) async {
    return await dioHelper.post(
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
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }

  Future<Either<Failure, Response>> fetchOffer({
    required String partition,
    required String brand,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partition/${ServerEndPoints.brandsCollection}/$brand/${ServerEndPoints.offersCollection}/$offerId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
