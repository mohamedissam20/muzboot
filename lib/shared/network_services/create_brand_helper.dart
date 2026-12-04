import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';

import '../../user/features/brands/data/models/brand_model.dart';
import '../../admin/features/create_brand/data/models/create_brand_account_result_model.dart';

class CreateBrandHelper {
  final DioHelper dioHelper;

  CreateBrandHelper({required this.dioHelper});

  Future<Either<Failure, CreateBrandAccountResultModel>> createBrand({
    required BrandModel brandModel,
    required String password,
    required File image,
    required File coverImage,
    required CancelToken cancelToken,
  }) async {
    throw UnimplementedError();
  }
}
