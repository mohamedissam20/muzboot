import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';
import '../entities/product_list_and_load_more_entity.dart';

class GetCategoryProductsUseCase {
  final BrandItemsRepositoryAbstraction repositoryAbstraction;

  const GetCategoryProductsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ProductListAndLoadMoreEntity>> call({required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken}) => repositoryAbstraction.getCategoryProducts(partitionId: partitionId, brandId: brandId, categoryId: categoryId, cancelToken: cancelToken);
}
