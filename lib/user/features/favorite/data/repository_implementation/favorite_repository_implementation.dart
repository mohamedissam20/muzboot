import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';

import '../../../../core/failures/failure_abstract_class.dart';
import '../../../../core/failures/failure_mapper.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import '../../../../core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../../../../core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import '../../../../core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import '../../../../core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class FavoriteRepositoryImplementation
    implements FavoriteRepositoryAbstraction {
  final FavoriteRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const FavoriteRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> deleteFakeLike({
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.deleteFakeLike(
        userId: userId,
        addressHeaders: addressHeaders,
        cancelToken: cancelToken,
      );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, OfferWithRealProductsValues>> getOffer({
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  }) async {
    try {
      final OfferWithRealProductsValues result =
          await remoteDataSourceAbstraction.getOffer(
            offerAddressHeadersModel: OfferAddressHeadersModel(
              offerPartition: offerAddressHeadersEntity.offerPartition,
              offerBrand: offerAddressHeadersEntity.offerBrand,
              offerId: offerAddressHeadersEntity.offerId,
            ),
            cancelToken: cancelToken,
          );

      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, ProductWithRealValues>> getProduct({
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  }) async {
    try {
      final ProductWithRealValues result = await remoteDataSourceAbstraction
          .getProduct(
            productAddressHeadersModel: ProductAddressHeadersModel(
              productPartition: productAddressHeadersEntity.productPartition,
              productBrand: productAddressHeadersEntity.productBrand,
              productCategory: productAddressHeadersEntity.productCategory,
              productId: productAddressHeadersEntity.productId,
            ),
            cancelToken: cancelToken,
          );

      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
