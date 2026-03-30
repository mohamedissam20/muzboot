import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/feature/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/feature/get_searched_products_and_offers/network/get_searched_products_and_offers_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

class GetSearchedProductsAndOffersRemoteDataSourceImplementation
    implements GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  final GetSearchedProductsAndOffersHelper getSearchedProductsAndOffersHelper;

  const GetSearchedProductsAndOffersRemoteDataSourceImplementation({
    required this.getSearchedProductsAndOffersHelper,
  });

  @override
  Future<List<OfferOrProductAbstractClass>> getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<OfferOrProductAbstractClass>> result =
        await getSearchedProductsAndOffersHelper.search(
      accessToken: accessToken,
      searchText: searchText,
      cancelToken: cancelToken,
      isUserApp: true,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<OfferOrProductAbstractClass> offersOrProducts) => offersOrProducts,
    );
  }
}

