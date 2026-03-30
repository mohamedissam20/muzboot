import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/feature/get_searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

class GetSearchedProductsAndOffersUseCase {
  final GetSearchedProductsAndOffersRepoAbstraction repositoryAbstraction;

  const GetSearchedProductsAndOffersUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List<OfferOrProductAbstractClass>>> call({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getSearchedProductsAndOffers(
      accessToken: accessToken,
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}

