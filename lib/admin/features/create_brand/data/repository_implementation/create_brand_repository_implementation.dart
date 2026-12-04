import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/create_brand/data/data_source/create_brand_remote_data_source_abstraction.dart';
import 'package:shopping/admin/features/create_brand/domain/repository_abstraction/create_brand_repository_abstraction.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';

import '../../../../../user/core/failures/failure_mapper.dart';
import '../models/create_brand_account_result_model.dart';

class CreateBrandRepositoryImplementation
    extends CreateBrandRepositoryAbstraction {
  final CreateBrandRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  CreateBrandRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, CreateBrandAccountResultModel>> createBrand({
    required BrandEntity brandEntity,
    required String password,
    required File mainImage,
    required File coverImage,
    required CancelToken cancelToken,
  }) async {
    try {
      final BrandModel brandModel = BrandModel(
        brandEmail: brandEntity.brandEmail,
        brandId: brandEntity.brandId,
        brandName: brandEntity.brandName,
        brandImage: brandEntity.brandImage,
        brandCoverImage: brandEntity.brandCoverImage,
        brandDescription: brandEntity.brandDescription,
        brandPhone: brandEntity.brandPhone,
        brandCountryKey: brandEntity.brandCountryKey,
        brandCountryCode: brandEntity.brandCountryCode,
        brandLatLng: brandEntity.brandLatLng,
        brandWrittenLocation: brandEntity.brandWrittenLocation,
        brandDelivery: brandEntity.brandDelivery,
        isBrandVerified: brandEntity.isBrandVerified,
        brandOrdersRate: brandEntity.brandOrdersRate,
        brandRank: brandEntity.brandRank,
        isBrandOpen: brandEntity.isBrandOpen,
        brandPartition: brandEntity.brandPartition,
      );

      final CreateBrandAccountResultModel createBrandAccountResultModel =
          await remoteDataSourceAbstraction.createBrand(
            brandModel: brandModel,
            password: password,
            mainImage: mainImage,
            coverImage: coverImage,
            cancelToken: cancelToken,
          );
      return Right(createBrandAccountResultModel);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
