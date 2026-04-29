import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';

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
  Future<Either<AppError, Unit>> deleteFakeLike({
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.deleteFakeLike(
      userId: userId,
      addressHeaders: addressHeaders,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, OfferWithRealProductsValues>> getOffer({
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.getOffer(
      offerAddressHeadersModel: OfferAddressHeadersModel(
        offerPartition: offerAddressHeadersEntity.offerPartition,
        offerBrand: offerAddressHeadersEntity.offerBrand,
        offerId: offerAddressHeadersEntity.offerId,
      ),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, ProductWithRealValues>> getProduct({
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.getProduct(
      productAddressHeadersModel: ProductAddressHeadersModel(
        productPartition: productAddressHeadersEntity.productPartition,
        productBrand: productAddressHeadersEntity.productBrand,
        productCategory: productAddressHeadersEntity.productCategory,
        productId: productAddressHeadersEntity.productId,
      ),
      cancelToken: cancelToken,
    );
  }
}
