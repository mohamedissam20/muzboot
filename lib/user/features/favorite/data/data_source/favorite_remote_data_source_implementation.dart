import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../../../../../shared/network_services/delete_fake_like_helper.dart';
import 'package:shopping/shared/components/methods/get_offer/network/get_offer_helper.dart';
import 'package:shopping/shared/components/methods/get_product/network/get_product_helper.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

class FavoriteRemoteDataSourceImplementation
    implements
        FavoriteRemoteDataSourceAbstraction,
        GetItemRemoteDataSourceAbstraction {
  final DeleteFakeLikeHelper deleteFakeLikeHelper;
  final GetProductHelper getProductHelper;
  final GetOfferHelper getOfferHelper;

  const FavoriteRemoteDataSourceImplementation({
    required this.deleteFakeLikeHelper,
    required this.getOfferHelper,
    required this.getProductHelper,
  });

  @override
  Future<Unit> deleteFakeLike({
    required String accessToken,
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deleteFakeLikeHelper
        .deleteFakeLike(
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
        await getOfferHelper.getOffer(
          accessToken: accessToken,
          offerAddressHeadersModel: offerAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferWithRealProductsValues offer) => offer,
    );
  }

  @override
  Future<ProductWithRealValues> getProduct({
    required String? accessToken,
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, ProductWithRealValues> result = await getProductHelper
        .getProduct(
          accessToken: accessToken,
          productAddressHeadersModel: productAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (ProductWithRealValues product) => product,
    );
  }
}
