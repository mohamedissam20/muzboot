import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';

import '../../domain/entities/offer_list_and_load_more_entity.dart';
import '../../domain/entities/product_list_and_load_more_entity.dart';

abstract class BrandItemsRemoteDataSourceAbstraction {
  Future<ProductListAndLoadMoreEntity> loadMoreCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  });
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  });
  Future<ProductListAndLoadMoreEntity> getCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  });
  Future<List<CategoryModel>> getCategories({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
  Future<OfferListAndLoadMoreEntity> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
}