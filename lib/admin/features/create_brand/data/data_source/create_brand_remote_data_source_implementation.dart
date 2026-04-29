import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/create_brand/data/data_source/create_brand_remote_data_source_abstraction.dart';

import '../../../../../user/core/failures/failure_abstract_class.dart';
import '../../../../../user/core/failures/failure_mapper.dart';
import '../../../../../shared/network_services/create_brand_helper.dart';
import '../../../../../user/features/brands/data/models/brand_model.dart';
import '../../../../../user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';

class CreateBrandRemoteDataSourceImplementation
    extends CreateBrandRemoteDataSourceAbstraction {
  final CreateBrandHelper createBrandHelper;

  CreateBrandRemoteDataSourceImplementation({required this.createBrandHelper});

  @override
  Future<LoginOrSignUpResultModel> createBrand({
    required BrandModel brandModel,
    required String password,
    required File mainImage,
    required File coverImage,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, LoginOrSignUpResultModel> result =
        await createBrandHelper.createBrand(
          brandModel: brandModel,
          password: password,
          image: mainImage,
          coverImage: coverImage,
          cancelToken: cancelToken,
        );

    return result.fold(
      (AppError failure) => /*throw FailureMapper.toException(failure)*/ throw Exception(),
      (LoginOrSignUpResultModel loginOrSignUpResultModel) =>
          loginOrSignUpResultModel,
    );
  }
}
