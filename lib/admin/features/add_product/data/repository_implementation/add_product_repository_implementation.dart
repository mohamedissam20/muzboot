import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/add_product/data/data_source/add_product_remote_data_source_abstraction.dart';
import 'package:shopping/admin/features/add_product/domain/repository_abstraction/add_product_repository_abstraction.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';

import '../../../../../shared/failures/failure_mapper.dart';

class AddProductRepositoryImplementation implements AddProductRepositoryAbstraction{

  final AddProductRemoteDataSourceAbstraction addProductRemoteDataSourceAbstraction;

  const AddProductRepositoryImplementation({required this.addProductRemoteDataSourceAbstraction});

  @override
  Future<Either<Failure, List<String>>> getBrandProductsNames({required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    try{
      final List<String> result = await addProductRemoteDataSourceAbstraction.getBrandProductsNames(partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories({required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    try{
      final List<String> result = await addProductRemoteDataSourceAbstraction.getCategories(partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> submitProduct({required ProductEntity productEntity, required List<File> images, required CancelToken cancelToken}) async {
    try{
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

      final Unit result = await addProductRemoteDataSourceAbstraction.submitProduct(productModel: productModel, images: images, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}