import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/failures.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class FirebaseSharedService {
  final DioHelper dioHelper;

  const FirebaseSharedService({required this.dioHelper});

  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
  }) async {
    final data = await image.readAsBytes();

    try {
      final Either<Failure, Response> result = await dioHelper.post(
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

      return result.fold((failure) => Left(failure), (response) {
        if (response.statusCode == 200 || response.statusCode == 201) {
          final url =
              "${ServerEndPoints.supabaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/$fullPath";
          return Right(url);
        }
        return Left(UnknownFailure("$response"));
      });
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<ProductModel?> fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) {
        if (failure.isRetryable) {
          throw FailureMapper.toException(failure);
        }
        return null;
      },
      (response) {
        final fields = response.data["fields"] as Map<String, dynamic>;
        final normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
        );
        return ProductModel.fromJson(normalMapValues);
      },
    );
  }
}
