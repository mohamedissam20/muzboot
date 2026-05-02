import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class BrandItemsRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> getBrandOffers({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
}
