import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../../user/features/brands/data/models/brand_model.dart';
import '../models/create_brand_account_result_model.dart';

abstract class CreateBrandRemoteDataSourceAbstraction {
  Future<CreateBrandAccountResultModel> createBrand({
    required BrandModel brandModel,
    required String password,
    required File mainImage,
    required File coverImage,
    required CancelToken cancelToken,
  });
}
