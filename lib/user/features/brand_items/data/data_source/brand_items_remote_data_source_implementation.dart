import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/get_brand_offers_helper.dart';
import 'package:shopping/shared/network_services/get_categories_helper.dart';
import 'package:shopping/shared/network_services/get_category_products_helper.dart';
import 'package:shopping/shared/network_services/get_searched_products_and_offers_helper.dart';
import 'package:shopping/shared/network_services/load_more_brand_offers_helper.dart';
import 'package:shopping/shared/network_services/load_more_category_products_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import 'package:shopping/user/features/brand_items/data/data_source/brand_items_remote_data_source_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../../../../../shared/network_services/get_product_helper.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class BrandItemsRemoteDataSourceImplementation implements BrandItemsRemoteDataSourceAbstraction,GetItemRemoteDataSourceAbstraction{

  final GetCategoriesHelper getCategoriesHelper;
  final GetCategoryProductsHelper getCategoryProductsHelper;
  final LoadMoreCategoryProductsHelper loadMoreCategoryProductsHelper;
  final GetBrandOffersHelper getBrandOffersHelper;
  final LoadMoreBrandOffersHelper loadMoreBrandOffersHelper;
  final GetSearchedProductsAndOffersHelper getSearchedProductsAndOffersHelper;
  final GetProductHelper getProductHelper;

  const BrandItemsRemoteDataSourceImplementation({
    required this.getCategoriesHelper,
    required this.getCategoryProductsHelper,
    required this.loadMoreCategoryProductsHelper,
    required this.getBrandOffersHelper,
    required this.loadMoreBrandOffersHelper,
    required this.getSearchedProductsAndOffersHelper,
    required this.getProductHelper,
  });

  @override
  Future<OfferListAndLoadMoreEntity> getBrandOffers({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result = await getBrandOffersHelper.getBrandOffers(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) => offerListAndLoadMoreModel,
    );
  }

  @override
  Future<List<String>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    final Either<Failure, List<String>> result = await getCategoriesHelper.getCategories(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<String> categories) => categories,
    );
  }

  @override
  Future<ProductListAndLoadMoreEntity> getCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken}) async {
    final Either<Failure, ProductListAndLoadMoreEntity> result = await getCategoryProductsHelper.getCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (ProductListAndLoadMoreEntity productListAndLoadMoreModel) => productListAndLoadMoreModel,
    );
  }

  @override
  Future<List<OfferOrProductAbstractClass>> getSearchedProductsAndOffers({required String? accessToken,required String searchText, required CancelToken cancelToken}) async {
    final Either<Failure, List<OfferOrProductAbstractClass>> result = await getSearchedProductsAndOffersHelper.search(accessToken: accessToken,searchText: searchText, cancelToken: cancelToken,isUserApp: true);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<OfferOrProductAbstractClass> offersOrProducts) => offersOrProducts,
    );
  }

  @override
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({required String? accessToken, required String partitionId, required String brandId, required int brandOffersListLength, required CancelToken cancelToken}) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result = await loadMoreBrandOffersHelper.loadMoreBrandOffers(accessToken: accessToken, partitionId: partitionId, brandId: brandId, brandOffersListLength: brandOffersListLength, cancelToken: cancelToken,);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) => offerListAndLoadMoreModel,
    );
  }

  @override
  Future<ProductListAndLoadMoreEntity> loadMoreCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken}) async {
    final Either<Failure, ProductListAndLoadMoreEntity> result = await loadMoreCategoryProductsHelper.loadMoreCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, categoryProductsListLength: categoryProductsListLength, cancelToken: cancelToken,);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (ProductListAndLoadMoreEntity productListAndLoadMoreModel) => productListAndLoadMoreModel,
    );
  }

  @override
  Future<ProductModel> getProduct({required String? accessToken,required ProductAddressHeadersModel productAddressHeadersModel,required CancelToken cancelToken}) async {
    final Either<Failure,ProductModel> result = await getProductHelper.getProduct(accessToken: accessToken,productAddressHeadersModel: productAddressHeadersModel,cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (ProductModel productModel) => productModel,
    );
  }

  @override
  Future<OfferModel> getOffer({required String? accessToken, required OfferAddressHeadersModel offerAddressHeadersModel, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }
}