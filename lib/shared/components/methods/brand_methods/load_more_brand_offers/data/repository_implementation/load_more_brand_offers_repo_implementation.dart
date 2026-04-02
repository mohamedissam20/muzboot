import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/load_more_brand_offers/data/data_source/load_more_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/load_more_brand_offers/domain/repository_abstraction/load_more_brand_offers_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class LoadMoreBrandOffersRepoImplementation
    implements LoadMoreBrandOffersRepoAbstraction {
  final LoadMoreBrandOffersRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  const LoadMoreBrandOffersRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    try {
      final OfferListAndLoadMoreEntity result =
          await remoteDataSourceAbstraction.loadMoreBrandOffers(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            brandOffersListLength: brandOffersListLength,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
