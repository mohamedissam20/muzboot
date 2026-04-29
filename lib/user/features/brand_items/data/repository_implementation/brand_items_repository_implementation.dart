import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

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
  Future<Either<AppError, ProductListAndLoadMoreEntity>>
  loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) {
    return brandItemsRemoteDataSourceAbstraction.loadMoreCategoryProducts(
      partitionId: partitionId,
      brandId: brandId,
      categoryId: categoryId,
      categoryProductsListLength: categoryProductsListLength,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) {
    return brandItemsRemoteDataSourceAbstraction.loadMoreBrandOffers(
      partitionId: partitionId,
      brandId: brandId,
      brandOffersListLength: brandOffersListLength,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, ProductListAndLoadMoreEntity>> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) {
    return brandItemsRemoteDataSourceAbstraction.getCategoryProducts(
      partitionId: partitionId,
      brandId: brandId,
      categoryId: categoryId,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, List<CategoryEntity>>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final result = await brandItemsRemoteDataSourceAbstraction.getCategories(
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(failure),
      (List<CategoryModel> categories) {
        final List<CategoryEntity> categoryEntities = categories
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
      },
    );
  }

  @override
  Future<Either<AppError, OfferListAndLoadMoreEntity>> getBrandOffers({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) {
    return brandItemsRemoteDataSourceAbstraction.getBrandOffers(
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: cancelToken,
    );
  }
}
