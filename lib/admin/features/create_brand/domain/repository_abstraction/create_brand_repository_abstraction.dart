import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';

import '../../../../../shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

abstract class CreateBrandRepositoryAbstraction{
  Future<Either<Failure, LoginOrSignUpResultModel>> createBrand({required BrandEntity brandEntity,required String password,required File mainImage, required File coverImage, required CancelToken cancelToken});
  Future<Either<Failure,List<String>>> getPartitionBrandsNames({required String partitionId,required CancelToken cancelToken});
  Future<Either<Failure,List<String>>> getPartitionBrandsEmails({required String partitionId,required CancelToken cancelToken});
  Future<Either<Failure,List<String>>> getPartitionBrandsPhones({required String partitionId,required CancelToken cancelToken});
}