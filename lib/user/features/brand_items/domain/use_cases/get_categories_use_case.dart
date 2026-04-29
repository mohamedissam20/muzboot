import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';

import '../repository_abstraction/brand_items_repository_abstraction.dart';

class GetCategoriesUseCase {
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetCategoriesUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, List<CategoryEntity>>> call({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getCategories(
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: cancelToken,
    );
  }
}
