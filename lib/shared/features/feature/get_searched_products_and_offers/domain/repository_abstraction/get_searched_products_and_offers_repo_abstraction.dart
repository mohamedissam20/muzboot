import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

abstract class GetSearchedProductsAndOffersRepoAbstraction {
  Future<Either<Failure, List<OfferOrProductAbstractClass>>>
      getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  });
}

