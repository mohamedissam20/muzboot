import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/get_brand_offers_helper.dart';
import 'package:shopping/shared/network_services/get_categories_helper.dart';
import 'package:shopping/shared/network_services/get_category_products_helper.dart';
import 'package:shopping/shared/network_services/get_searched_products_and_offers_helper.dart';
import 'package:shopping/shared/network_services/load_more_brand_offers_helper.dart';
import 'package:shopping/shared/network_services/load_more_category_products_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/get_offer/network/get_offer_helper.dart';
import 'package:shopping/shared/components/methods/get_product/network/get_product_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/brand_items/data/brand_items_remote_data_source_abstraction.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class BrandItemsRemoteDataSourceImplementation
    implements
        BrandItemsRemoteDataSourceAbstraction,
        GetItemRemoteDataSourceAbstraction {
  final GetCategoriesHelper getCategoriesHelper;
  final GetCategoryProductsHelper getCategoryProductsHelper;
  final LoadMoreCategoryProductsHelper loadMoreCategoryProductsHelper;
  final GetBrandOffersHelper getBrandOffersHelper;
  final LoadMoreBrandOffersHelper loadMoreBrandOffersHelper;
  final GetSearchedProductsAndOffersHelper getSearchedProductsAndOffersHelper;
  final GetProductHelper getProductHelper;
  final GetOfferHelper getOfferHelper;

  const BrandItemsRemoteDataSourceImplementation({
    required this.getCategoriesHelper,
    required this.getCategoryProductsHelper,
    required this.loadMoreCategoryProductsHelper,
    required this.getBrandOffersHelper,
    required this.loadMoreBrandOffersHelper,
    required this.getSearchedProductsAndOffersHelper,
    required this.getProductHelper,
    required this.getOfferHelper,
  });

  @override
  Future<OfferListAndLoadMoreEntity> getBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result =
        await getBrandOffersHelper.getBrandOffers(
          accessToken: accessToken,
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) =>
          offerListAndLoadMoreModel,
    );
  }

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
          isUserApp: true,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<RealValuesAbstractClass> items) => items,
    );
  }

  @override
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result =
        await loadMoreBrandOffersHelper.loadMoreBrandOffers(
          accessToken: accessToken,
          partitionId: partitionId,
          brandId: brandId,
          brandOffersListLength: brandOffersListLength,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) =>
          offerListAndLoadMoreModel,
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
  Future<ProductWithRealValues> getProduct({
    required String? accessToken,
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, ProductWithRealValues> result = await getProductHelper
        .getProduct(
          accessToken: accessToken,
          productAddressHeadersModel: productAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (ProductWithRealValues product) => product,
    );
  }

  @override
  Future<OfferWithRealProductsValues> getOffer({
    required String? accessToken,
    required OfferAddressHeadersModel offerAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OfferWithRealProductsValues> result =
        await getOfferHelper.getOffer(
          accessToken: accessToken,
          offerAddressHeadersModel: offerAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (OfferWithRealProductsValues offer) => offer,
    );
  }
}
