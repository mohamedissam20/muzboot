import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_categories/data/data_source/get_categories_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_categories/domain/repository_abstraction/get_categories_repo_abstraction.dart';

class GetCategoriesRepoImplementation implements GetCategoriesRepoAbstraction {
  final GetCategoriesRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const GetCategoriesRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, List<String>>> getCategories({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<String> result = await remoteDataSourceAbstraction
          .getCategories(
            accessToken: accessToken,
            partitionId: partitionId,
            brandId: brandId,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
