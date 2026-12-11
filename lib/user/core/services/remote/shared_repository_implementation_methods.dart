import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/storage_path_encoding.dart';

class SharedRepositoryImplementationMethods {
  final FirebaseSharedHelper firebaseSharedHelper;

  SharedRepositoryImplementationMethods({required this.firebaseSharedHelper});

  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
    required String accessToken,
  }) async {
    final Uint8List data = await image.readAsBytes();
    final Either<Failure, Response> result = await firebaseSharedHelper
        .uploadImage(
          fullPath: fullPath,
          image: image,
          cancelToken: cancelToken,
          data: data,
          accessToken: accessToken,
        );

    return result.fold((failure) => Left(failure), (response) {
      final url =
          "${ServerEndPoints.supabaseBaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/${encodeStorageObjectPath(fullPath)}";
      return Right(url);
    });
  }

  Future<Either<Failure, Unit>> deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final result = await firebaseSharedHelper.deleteImage(
      fullPath: fullPath,
      accessToken: accessToken,
      cancelToken: cancelToken,
    );

    return result.fold((failure) {
      if (failure is NotFoundFailure) return const Right(unit);
      return Left(failure);
    }, (_) => const Right(unit));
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
