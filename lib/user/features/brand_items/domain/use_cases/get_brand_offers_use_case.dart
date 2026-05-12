import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';
import '../entities/offer_list_and_load_more_entity.dart';

class GetBrandOffersUseCase {
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetBrandOffersUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, OfferListAndLoadMoreEntity>> call({required String partitionId, required String brandId, required CancelToken cancelToken})=> repositoryAbstraction.getBrandOffers(partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);
}