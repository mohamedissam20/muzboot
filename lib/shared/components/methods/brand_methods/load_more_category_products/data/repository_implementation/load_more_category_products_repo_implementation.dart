import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/load_more_category_products/data/data_source/load_more_category_products_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/load_more_category_products/domain/repository_abstraction/load_more_category_products_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class LoadMoreCategoryProductsRepoImplementation
    implements LoadMoreCategoryProductsRepoAbstraction {
  final LoadMoreCategoryProductsRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  const LoadMoreCategoryProductsRepoImplementation({
    required this.remoteDataSourceAbstraction,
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
          await remoteDataSourceAbstraction.loadMoreCategoryProducts(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            categoryId: categoryId,
            categoryProductsListLength: categoryProductsListLength,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
