import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';

import '../entities/offer_list_and_load_more_entity.dart';
import '../entities/product_list_and_load_more_entity.dart';

abstract class BrandItemsRepositoryAbstraction {
  Future<Map<String, Either<Failure, ProductListAndLoadMoreEntity>>>
  loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, BrandItemsData>> getBrandItemsData({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
}
