import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/get_searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';

class GetSearchedProductsAndOffersRepoImplementation
    implements GetSearchedProductsAndOffersRepoAbstraction {
  final GetSearchedProductsAndOffersRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  const GetSearchedProductsAndOffersRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, List<RealValuesAbstractClass>>>
  getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<RealValuesAbstractClass> result =
          await remoteDataSourceAbstraction.getSearchedProductsAndOffers(
            accessToken: accessToken,
            searchText: searchText,
            cancelToken: cancelToken,
          );

      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
