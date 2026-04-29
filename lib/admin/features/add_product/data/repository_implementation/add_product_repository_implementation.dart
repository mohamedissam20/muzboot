import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/add_product/data/data_source/add_product_remote_data_source_abstraction.dart';
import 'package:shopping/admin/features/add_product/domain/repository_abstraction/add_product_repository_abstraction.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';

import '../../../../../user/core/failures/failure_mapper.dart';

class AddProductRepositoryImplementation
    implements SubmitProductRepositoryAbstraction {
  final SubmitProductRemoteDataSourceAbstraction
  submitProductRemoteDataSourceAbstraction;

  const AddProductRepositoryImplementation({
    required this.submitProductRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, Unit>> submitProduct({
    required ProductEntity productEntity,
    required List<File> images,
    required CancelToken cancelToken,
  }) async {
    try {
      final ProductModel productModel = ProductModel(
        productId: productEntity.productId,
        productFullStars: productEntity.productFullStars,
        productHalfStars: productEntity.productHalfStars,
        productEmptyStars: productEntity.productEmptyStars,
        productDescription: productEntity.productDescription,
        productImages: productEntity.productImages,
        productName: productEntity.productName,
        productPrice: productEntity.productPrice,
        productPartition: productEntity.productPartition,
        productBrand: productEntity.productBrand,
        productCategory: productEntity.productCategory,
        productSpecifies: productEntity.productSpecifies,
        productAdditions: productEntity.productAdditions,
        productMaxPieces: productEntity.productMaxPieces,
      );

      final Unit result = await submitProductRemoteDataSourceAbstraction
          .submitProduct(
            productModel: productModel,
            images: images,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
