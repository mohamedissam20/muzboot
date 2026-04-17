import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../domain/entities/offer_list_and_load_more_entity.dart';
import '../../domain/entities/product_list_and_load_more_entity.dart';
import '../data_source/brand_items_remote_data_source_abstraction.dart';

class BrandItemsRepositoryImplementation
    extends BrandItemsRepositoryAbstraction {
  final BrandItemsRemoteDataSourceAbstraction
  brandItemsRemoteDataSourceAbstraction;

  BrandItemsRepositoryImplementation({
    required this.brandItemsRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, ProductListAndLoadMoreEntity>>
  loadMoreCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) async {
    try {
      final ProductListAndLoadMoreEntity result =
          await brandItemsRemoteDataSourceAbstraction.loadMoreCategoryProducts(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            categoryId: categoryId,
            categoryProductsListLength: categoryProductsListLength,
            cancelToken: cancelToken,
          );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    try {
      final OfferListAndLoadMoreEntity result =
          await brandItemsRemoteDataSourceAbstraction.loadMoreBrandOffers(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            brandOffersListLength: brandOffersListLength,
            cancelToken: cancelToken,
          );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, ProductListAndLoadMoreEntity>> getCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) async {
    try {
      final ProductListAndLoadMoreEntity result =
          await brandItemsRemoteDataSourceAbstraction.getCategoryProducts(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            categoryId: categoryId,
            cancelToken: cancelToken,
          );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<CategoryModel> result =
          await brandItemsRemoteDataSourceAbstraction.getCategories(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            cancelToken: cancelToken,
          );
      final List<CategoryEntity> categoryEntities = result
          .map(
            (model) => CategoryEntity(
              categoryId: model.categoryId,
              categoryName: model.categoryName,
              categoryImageURL: model.categoryImageURL,
              categoryPartition: model.categoryPartition,
              categoryBrand: model.categoryBrand,
            ),
          )
          .toList();
      return Right(categoryEntities);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    try {
      final OfferListAndLoadMoreEntity result =
          await brandItemsRemoteDataSourceAbstraction.getBrandOffers(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            cancelToken: cancelToken,
          );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
