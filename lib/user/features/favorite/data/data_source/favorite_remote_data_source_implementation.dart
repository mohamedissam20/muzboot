import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/network/favourite_helper.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import '../../../../core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import '../../../../core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class FavoriteRemoteDataSourceImplementation
    implements FavoriteRemoteDataSourceAbstraction {
  final FavouriteHelper favouriteHelper;

  const FavoriteRemoteDataSourceImplementation({required this.favouriteHelper});

  @override
  Future<Unit> deleteFakeLike({
    required String accessToken,
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await favouriteHelper.deleteFakeLike(
      accessToken: accessToken,
      userId: userId,
      addressHeaders: addressHeaders,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<OfferWithRealProductsValues> getOffer({
    required String? accessToken,
    required OfferAddressHeadersModel offerAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OfferWithRealProductsValues> result =
        await favouriteHelper.getOffer(
          accessToken: accessToken,
          offerAddressHeadersModel: offerAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferWithRealProductsValues offerWithRealProductsValues) =>
          offerWithRealProductsValues,
    );
  }

  @override
  Future<ProductWithRealValues> getProduct({
    required String? accessToken,
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, ProductWithRealValues> result = await favouriteHelper
        .getProduct(
          accessToken: accessToken,
          productAddressHeadersModel: productAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (ProductWithRealValues productWithRealValues) => productWithRealValues,
    );
  }
}
