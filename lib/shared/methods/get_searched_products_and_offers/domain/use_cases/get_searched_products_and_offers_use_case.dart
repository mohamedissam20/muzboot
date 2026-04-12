import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class GetSearchedProductsAndOffersUseCase {
  final GetSearchedProductsAndOffersRepoAbstraction repositoryAbstraction;

  const GetSearchedProductsAndOffersUseCase({
    required this.repositoryAbstraction,
  });

  Future<Either<Failure, List<RealValuesAbstractClass>>> call({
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
