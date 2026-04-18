import 'package:dio/dio.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';

abstract class BrandsRemoteDataSourceAbstraction {
  Future<List<BrandModel>> getBrands({
    required String partitionId,
    required CancelToken cancelToken,
  });
}
