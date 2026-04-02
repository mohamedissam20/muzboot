import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_category_products/data/data_source/get_category_products_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_category_products/network/get_category_products_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class GetCategoryProductsRemoteDataSourceImplementation
    implements GetCategoryProductsRemoteDataSourceAbstraction {
  final GetCategoryProductsHelper getCategoryProductsHelper;

  const GetCategoryProductsRemoteDataSourceImplementation({
    required this.getCategoryProductsHelper,
  });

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
}
