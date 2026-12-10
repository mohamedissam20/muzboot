import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/create_brand/domain/repository_abstraction/create_brand_repository_abstraction.dart';

import '../../../../../user/core/failures/failure.dart';
import '../../../../../user/features/brands/domain/entities/brand_entity.dart';
// import '../../../../../user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';

class CreateBrandUseCase {
  final CreateBrandRepositoryAbstraction repositoryAbstraction;

  const CreateBrandUseCase({required this.repositoryAbstraction});

  // Future<Either<Failure, LoginOrSignUpResultModel>> call({
  //   required BrandEntity brandEntity,
  //   required String password,
  //   required File mainImage,
  //   required File coverImage,
  //   required CancelToken cancelToken,
  // }) => repositoryAbstraction.createBrand(
  //   brandEntity: brandEntity,
  //   password: password,
  //   mainImage: mainImage,
  //   coverImage: coverImage,
  //   cancelToken: cancelToken,
  // );
}
