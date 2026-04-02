import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_brand_offers/data/data_source/get_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_brand_offers/domain/repository_abstraction/get_brand_offers_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class GetBrandOffersRepoImplementation
    implements GetBrandOffersRepoAbstraction {
  final GetBrandOffersRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const GetBrandOffersRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    try {
      final OfferListAndLoadMoreEntity result =
          await remoteDataSourceAbstraction.getBrandOffers(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
