import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/brand_items/data/brand_items_remote_data_source_abstraction.dart';
import '../../../../../shared/components/methods/brand_methods/get_categories/network/get_categories_helper.dart';
import '../../../../../shared/components/methods/brand_methods/get_category_products/network/get_category_products_helper.dart';
import '../../../../../shared/components/methods/get_searched_products_and_offers/network/get_searched_products_and_offers_helper.dart';
import '../../../../../shared/components/methods/brand_methods/load_more_category_products/network/load_more_category_products_helper.dart';
import '../../../../../shared/shared_entities_and_models/item/real_values_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class AddOfferRemoteDataSourceImplementation
    extends BrandItemsRemoteDataSourceAbstraction {
  final GetCategoriesHelper getCategoriesHelper;
  final GetCategoryProductsHelper getCategoryProductsHelper;
  final LoadMoreCategoryProductsHelper loadMoreCategoryProductsHelper;
  final GetSearchedProductsAndOffersHelper getSearchedProductsAndOffersHelper;

  AddOfferRemoteDataSourceImplementation({
    required this.getCategoriesHelper,
    required this.getCategoryProductsHelper,
    required this.loadMoreCategoryProductsHelper,
    required this.getSearchedProductsAndOffersHelper,
  });

  @override
  Future<List<String>> getCategories({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<String>> result = await getCategoriesHelper
        .getCategories(
          accessToken: accessToken,
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<String> categories) => categories,
    );
  }

  @override
  Future<ProductListAndLoadMoreEntity> getCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, ProductListAndLoadMoreEntity> result =
        await getCategoryProductsHelper.getCategoryProducts(
          accessToken: accessToken,
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (ProductListAndLoadMoreEntity productListAndLoadMoreModel) =>
          productListAndLoadMoreModel,
    );
  }

  @override
  Future<List<RealValuesAbstractClass>> getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<RealValuesAbstractClass>> result =
        await getSearchedProductsAndOffersHelper.search(
          accessToken: accessToken,
          searchText: searchText,
          cancelToken: cancelToken,
          isUserApp: false,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<RealValuesAbstractClass> items) => items,
    );
  }

  @override
  Future<ProductListAndLoadMoreEntity> loadMoreCategoryProducts({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required String categoryId,
    required int categoryProductsListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, ProductListAndLoadMoreEntity> result =
        await loadMoreCategoryProductsHelper.loadMoreCategoryProducts(
          accessToken: accessToken,
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
          categoryProductsListLength: categoryProductsListLength,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (ProductListAndLoadMoreEntity productListAndLoadMoreModel) =>
          productListAndLoadMoreModel,
    );
  }

  @override
  Future<OfferListAndLoadMoreEntity> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) {
    throw UnimplementedError();
  }
}
