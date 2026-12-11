import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class SharedRepositoryImplementationMethods {
  final FirebaseSharedHelper firebaseSharedHelper;

  SharedRepositoryImplementationMethods({required this.firebaseSharedHelper});

  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
  }) async {
    final Uint8List data;
    try {
      data = await image.readAsBytes();
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    final Either<Failure, Response> result = await firebaseSharedHelper
        .uploadImage(
          fullPath: fullPath,
          image: image,
          cancelToken: cancelToken,
          data: data,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected an image upload failure'),
      );
      return Left(failure);
    }

    final String url =
        "${ServerEndPoints.supabaseBaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/${fullPath.split('/').map(Uri.encodeComponent).join('/')}";
    return Right(url);
  }

  Future<Either<Failure, ProductModel>> fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final result = await firebaseSharedHelper.fetchProduct(
      partition: partition,
      brand: brand,
      category: category,
      productId: productId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) {
        return Left(failure);
      },
      (response) {
        final fields = response.data["fields"] as Map<String, dynamic>;
        final normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
        );
        return Right(ProductModel.fromJson(normalMapValues));
      },
    );
  }
}
