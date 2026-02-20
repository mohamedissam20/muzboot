import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class GetBrandOffersUseCase{
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetBrandOffersUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,OfferListAndLoadMoreEntity>> call({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,})=> repositoryAbstraction.getBrandOffers(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken,);
}