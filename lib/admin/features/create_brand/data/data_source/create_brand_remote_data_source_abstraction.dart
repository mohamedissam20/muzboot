import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../../shared/shared_entities_and_models/brand/brand_model.dart';
import '../../../../../shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

abstract class CreateBrandRemoteDataSourceAbstraction{
  Future<LoginOrSignUpResultModel> createBrand({required BrandModel brandModel,required String password,required File mainImage, required File coverImage, required CancelToken cancelToken});
  Future<List<String>> getPartitionBrandsNames({required String partitionId,required CancelToken cancelToken});
  Future<List<String>> getPartitionBrandsEmails({required String partitionId,required CancelToken cancelToken});
  Future<List<String>> getPartitionBrandsPhones({required String partitionId,required CancelToken cancelToken});
}