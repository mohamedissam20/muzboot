import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class GetSearchedProductsAndOffersRepoImplementation
    implements GetSearchedProductsAndOffersRepoAbstraction {
  final GetSearchedProductsAndOffersRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  const GetSearchedProductsAndOffersRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, List<RealValuesAbstractClass>>>
  getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    return await remoteDataSourceAbstraction.getSearchedProductsAndOffers(
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}
