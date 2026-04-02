import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_categories/data/data_source/get_categories_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/brand_methods/get_categories/network/get_categories_helper.dart';

class GetCategoriesRemoteDataSourceImplementation
    implements GetCategoriesRemoteDataSourceAbstraction {
  final GetCategoriesHelper getCategoriesHelper;

  const GetCategoriesRemoteDataSourceImplementation({
    required this.getCategoriesHelper,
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
}
