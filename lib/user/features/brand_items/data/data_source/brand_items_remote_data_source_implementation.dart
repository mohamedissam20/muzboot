import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/data/data_source/brand_items_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../domain/entities/offer_list_and_load_more_entity.dart';
import '../../domain/entities/product_list_and_load_more_entity.dart';
import '../../network/brand_items_helper.dart';

class BrandItemsRemoteDataSourceImplementation extends BrandItemsRemoteDataSourceAbstraction {
  final BrandItemsHelper brandItemsHelper;

  BrandItemsRemoteDataSourceImplementation({required this.brandItemsHelper});

  @override
  Future<ProductListAndLoadMoreEntity> loadMoreCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken}) async {
    final Either<Failure, ProductListAndLoadMoreEntity> result = await brandItemsHelper.loadMoreCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, categoryProductsListLength: categoryProductsListLength, cancelToken: cancelToken);

    return result.fold((Failure failure) => throw FailureMapper.toException(failure), (ProductListAndLoadMoreEntity productListAndLoadMoreModel) => productListAndLoadMoreModel);
  }

  @override
  Future<OfferListAndLoadMoreEntity> loadMoreBrandOffers({required String? accessToken, required String partitionId, required String brandId, required int brandOffersListLength, required CancelToken cancelToken}) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result = await brandItemsHelper.loadMoreBrandOffers(accessToken: accessToken, partitionId: partitionId, brandId: brandId, brandOffersListLength: brandOffersListLength, cancelToken: cancelToken);

    return result.fold((Failure failure) => throw FailureMapper.toException(failure), (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) => offerListAndLoadMoreModel);
  }

  @override
  Future<ProductListAndLoadMoreEntity> getCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken}) async {
    final Either<Failure, ProductListAndLoadMoreEntity> result = await brandItemsHelper.getCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, cancelToken: cancelToken);

    return result.fold((Failure failure) => throw FailureMapper.toException(failure), (ProductListAndLoadMoreEntity productListAndLoadMoreModel) => productListAndLoadMoreModel);
  }

  @override
  Future<List<CategoryModel>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    final Either<Failure, List<CategoryModel>> result = await brandItemsHelper.getCategories(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);

    return result.fold((Failure failure) => throw FailureMapper.toException(failure), (List<CategoryModel> categories) => categories);
  }

  @override
  Future<OfferListAndLoadMoreEntity> getBrandOffers({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    final Either<Failure, OfferListAndLoadMoreEntity> result = await brandItemsHelper.getBrandOffers(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);

    return result.fold((Failure failure) => throw FailureMapper.toException(failure), (OfferListAndLoadMoreEntity offerListAndLoadMoreModel) => offerListAndLoadMoreModel);
  }
}
