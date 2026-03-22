import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/create_brand/data/data_source/create_brand_remote_data_source_abstraction.dart';
import 'package:shopping/admin/features/create_brand/domain/repository_abstraction/create_brand_repository_abstraction.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_model.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

class CreateBrandRepositoryImplementation extends CreateBrandRepositoryAbstraction{
  final CreateBrandRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  CreateBrandRepositoryImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, LoginOrSignUpResultModel>> createBrand({required BrandEntity brandEntity,required String password, required File mainImage, required File coverImage, required CancelToken cancelToken})async {
    try{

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

      final LoginOrSignUpResultModel loginOrSignUpResultModel = await remoteDataSourceAbstraction.createBrand(brandModel: brandModel,password: password, mainImage: mainImage, coverImage: coverImage, cancelToken: cancelToken);
      return Right(loginOrSignUpResultModel);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getPartitionBrandsEmails({required String partitionId, required CancelToken cancelToken})async {
    try{
      final List<String> result = await remoteDataSourceAbstraction.getPartitionBrandsEmails(partitionId: partitionId, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getPartitionBrandsNames({required String partitionId, required CancelToken cancelToken})async {
   try{
      final List<String> result = await remoteDataSourceAbstraction.getPartitionBrandsNames(partitionId: partitionId, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getPartitionBrandsPhones({required String partitionId, required CancelToken cancelToken})async {
    try{
      final List<String> result = await remoteDataSourceAbstraction.getPartitionBrandsPhones(partitionId: partitionId, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }


}