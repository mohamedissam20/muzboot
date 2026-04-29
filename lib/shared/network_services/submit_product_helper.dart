import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/unknown_failure.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../user/core/failures/failure_abstract_class.dart';
import '../../user/core/failures/failure_mapper.dart';
import '../../user/core/features/item/data/models/product_models/product_model.dart';

class SubmitProductHelper {
  final Dio dio;
  const SubmitProductHelper({required this.dio});

  Future<Either<AppError, Unit>> submitProduct({
    required String? accessToken,
    required ProductModel productModel,
    required List<File> images,
    required CancelToken cancelToken,
  }) async {
    return Left(UnknownFailure("Unexpected"));
    // final String categoryId = firestoreAutoId();
    // final String productId = firestoreAutoId();

    // final Map<String, dynamic> baseFields = {
    //   ProductModel.productIdEndPoint: firestoreValue(productId),
    //   ProductModel.productFullStarsEndPoint: firestoreValue(0),
    //   ProductModel.productHalfStarsEndPoint: firestoreValue(0),
    //   ProductModel.productEmptyStarsEndPoint: firestoreValue(5),
    //   ProductModel.productDescriptionEndPoint: firestoreValue(
    //     productModel.productDescription,
    //   ),
    //   ProductModel.productNameEndPoint: firestoreValue(
    //     productModel.productName,
    //   ),
    //   ProductModel.productPriceEndPoint: firestoreValue(
    //     productModel.productPrice,
    //   ),
    //   ProductModel.productPartitionEndPoint: firestoreValue(
    //     productModel.productPartition,
    //   ),
    //   ProductModel.productBrandEndPoint: firestoreValue(
    //     productModel.productBrand,
    //   ),
    //   ProductModel.productCategoryEndPoint: firestoreValue(
    //     productModel.productCategory,
    //   ),
    //   ProductModel.productSpecifiesEndPoint: firestoreValue(
    //     productModel.productSpecifies,
    //   ),
    //   ProductModel.productAdditionsEndPoint: firestoreValue(
    //     productModel.productAdditions,
    //   ),
    //   ProductModel.productMaxPiecesEndPoint: firestoreValue(
    //     productModel.productMaxPieces,
    //   ),
    // };

    // final uploadFutures = List.generate(images.length, (i) async {
    //   final imageId = firestoreAutoId();

    //   final fullPath = Uri.encodeComponent(
    //     "partitions_images/${productModel.productPartition}/"
    //     "brands_images/${productModel.productBrand}/"
    //     "categories/${productModel.productCategory}/"
    //     "products_images/$productId/"
    //     "${ServerEndPoints.productImageEndPoint}/$imageId",
    //   );

    //   return await uploadImage(
    //     fullPath: fullPath,
    //     image: images[i],
    //     cancelToken: cancelToken,
    //     accessToken: accessToken,
    //     dio: dio,
    //   );
    // });

    // final List<Either<AppError, String>> results = await Future.wait(
    //   uploadFutures,
    // );

    // final List<String> imagesURLs = [];

    // for (final r in results) {
    //   if (r.isLeft()) {
    //     return Left(r.swap().getOrElse(() => UnknownFailure("Unexpected")));
    //   }
    //   imagesURLs.add(r.getOrElse(() => ""));
    // }

    // baseFields[ProductModel.productImagesEndPoint] = firestoreValue(imagesURLs);

    // final Map<String, dynamic> data = {"fields": baseFields};

    // try {
    //   await dio.post(
    //     "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productModel.productPartition}/${ServerEndPoints.brandsCollection}/${productModel.productBrand}/${ServerEndPoints.categoriesCollection}",
    //     options: Options(
    //       headers: {
    //         "Content-Type": "application/json",
    //         if (accessToken != null) "Authorization": 'Bearer $accessToken',
    //       },
    //     ),
    //     queryParameters: {"documentId": productModel.productCategory},
    //     data: {
    //       "fields": {
    //         "category_name": firestoreValue(productModel.productCategory),
    //         "category_partition": firestoreValue(productModel.productPartition),
    //         "category_brand": firestoreValue(productModel.productBrand),
    //       },
    //     },
    //     cancelToken: cancelToken,
    //   );

    //   await dio.post(
    //     "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productModel.productPartition}/${ServerEndPoints.brandsCollection}/${productModel.productBrand}/${ServerEndPoints.categoriesCollection}/${productModel.productCategory}/${ServerEndPoints.productsCollection}",
    //     options: Options(
    //       headers: {
    //         "Content-Type": "application/json",
    //         if (accessToken != null) "Authorization": 'Bearer $accessToken',
    //       },
    //     ),
    //     queryParameters: {"documentId": productId},
    //     data: data,
    //     cancelToken: cancelToken,
    //   );

    //   return Right(unit);
    // } on Exception catch (e) {
    //   return Left(AppErrorMapper.fromException(e));
    // }
  }
}
