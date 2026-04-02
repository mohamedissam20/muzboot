import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_brand_offers/domain/repository_abstraction/get_brand_offers_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class GetBrandOffersUseCase {
  final GetBrandOffersRepoAbstraction repositoryAbstraction;
  const GetBrandOffersUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, OfferListAndLoadMoreEntity>> call({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getBrandOffers(
      accessToken: accessToken,
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: cancelToken,
    );
  }
}
