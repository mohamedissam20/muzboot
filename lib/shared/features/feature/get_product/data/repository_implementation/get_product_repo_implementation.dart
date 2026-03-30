import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/feature/get_product/data/data_source/get_product_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/feature/get_product/domain/repository_abstraction/get_product_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';

class GetProductRepoImplementation implements GetProductRepoAbstraction {
  final GetProductRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const GetProductRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, ProductEntity>> getProduct({
    required String? accessToken,
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  }) async {
    try {
      final ProductModel result = await remoteDataSourceAbstraction.getProduct(
        accessToken: accessToken,
        productAddressHeadersModel: ProductAddressHeadersModel(
          productPartition: productAddressHeadersEntity.productPartition,
          productBrand: productAddressHeadersEntity.productBrand,
          productCategory: productAddressHeadersEntity.productCategory,
          productId: productAddressHeadersEntity.productId,
        ),
        cancelToken: cancelToken,
      );

      return Right(
        ProductEntity(
          productId: result.productId,
          productFullStars: result.productFullStars,
          productHalfStars: result.productHalfStars,
          productEmptyStars: result.productEmptyStars,
          productDescription: result.productDescription,
          productImages: result.productImages,
          productName: result.productName,
          productPrice: result.productPrice,
          productPartition: result.productPartition,
          productBrand: result.productBrand,
          productCategory: result.productCategory,
          productSpecifies: result.productSpecifies,
          productAdditions: result.productAdditions,
          productMaxPieces: result.productMaxPieces,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

