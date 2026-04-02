import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_categories/domain/repository_abstraction/get_categories_repo_abstraction.dart';

class GetCategoriesUseCase {
  final GetCategoriesRepoAbstraction repositoryAbstraction;
  const GetCategoriesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List<String>>> call({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getCategories(
      accessToken: accessToken,
      partitionId: partitionId,
      brandId: brandId,
      cancelToken: cancelToken,
    );
  }
}
