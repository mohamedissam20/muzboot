import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/search_products/domain/repository_abstraction/get_searched_products_repo_abstraction.dart';

class GetSearchedProductsUseCase {
  final GetSearchedProductsRepoAbstraction repositoryAbstraction;

  const GetSearchedProductsUseCase({
    required this.repositoryAbstraction,
  });

  Future<Either<Failure, List<dynamic>>> call({
    required String searchText,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getSearchedProducts(
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}
