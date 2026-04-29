import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';

import '../entities/offer_list_and_load_more_entity.dart';
import '../entities/product_list_and_load_more_entity.dart';

abstract class BrandItemsRepositoryAbstraction {
  Future<Either<AppError, ProductListAndLoadMoreEntity>>
  loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, ProductListAndLoadMoreEntity>> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<CategoryEntity>>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
}
