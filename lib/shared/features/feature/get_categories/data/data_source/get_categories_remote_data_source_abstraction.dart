import 'package:dio/dio.dart';

abstract class GetCategoriesRemoteDataSourceAbstraction {
  Future<List<String>> getCategories({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  });
}

