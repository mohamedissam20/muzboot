import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class BrandItemsRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> getBrandOffers({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
}
