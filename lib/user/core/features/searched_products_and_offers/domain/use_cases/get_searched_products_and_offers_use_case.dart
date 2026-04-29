import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class GetSearchedProductsAndOffersUseCase {
  final GetSearchedProductsAndOffersRepoAbstraction repositoryAbstraction;

  const GetSearchedProductsAndOffersUseCase({
    required this.repositoryAbstraction,
  });

  Future<Either<AppError, List<RealValuesAbstractClass>>> call({
    required String searchText,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getSearchedProductsAndOffers(
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}
