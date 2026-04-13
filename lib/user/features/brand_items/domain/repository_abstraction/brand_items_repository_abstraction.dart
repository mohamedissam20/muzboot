import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../entities/offer_list_and_load_more_entity.dart';
import '../entities/product_list_and_load_more_entity.dart';

abstract class BrandItemsRepositoryAbstraction {
  Future<Either<Failure, ProductListAndLoadMoreEntity>> loadMoreCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken});

  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({required String? accessToken, required String partitionId, required String brandId, required int brandOffersListLength, required CancelToken cancelToken});

  Future<Either<Failure, ProductListAndLoadMoreEntity>> getCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken});

  Future<Either<Failure, List<CategoryEntity>>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken});

  Future<Either<Failure, OfferListAndLoadMoreEntity>> getBrandOffers({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken});
}
