import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';

import '../entities/create_brand_account_result_entity.dart';

abstract class CreateBrandRepositoryAbstraction {
  Future<Either<Failure, CreateBrandAccountResultEntity>> createBrand({
    required BrandEntity brandEntity,
    required String password,
    required File mainImage,
    required File coverImage,
    required CancelToken cancelToken,
  });
}
