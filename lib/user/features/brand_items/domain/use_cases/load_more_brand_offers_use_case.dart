import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/brand_items/domain/entities/offer_list_and_load_more_entity.dart';

import '../repository_abstraction/brand_items_repository_abstraction.dart';

class LoadMoreBrandOffersUseCase {
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const LoadMoreBrandOffersUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, OfferListAndLoadMoreEntity>> call({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.loadMoreBrandOffers(
      accessToken: accessToken,
      partitionId: partitionId,
      brandId: brandId,
      brandOffersListLength: brandOffersListLength,
      cancelToken: cancelToken,
    );
  }
}
