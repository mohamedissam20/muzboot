import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

import '../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';

abstract class FavoriteRepositoryAbstraction {
  Future<Either<AppError, Unit>> deleteFakeLike({
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, OfferWithRealProductsValues>> getOffer({
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, ProductWithRealValues>> getProduct({
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  });
}
