import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_model.dart';

abstract class BrandsRemoteDataSourceAbstraction{
  Future<List<BrandModel>> getBrands({required String? accessToken,required String partitionId,required CancelToken cancelToken,});
}