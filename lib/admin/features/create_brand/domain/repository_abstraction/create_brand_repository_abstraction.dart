import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';

abstract class CreateBrandRepositoryAbstraction{
  Future<Either<Failure, Unit>> createBrandData({required BrandEntity brandEntity,required File mainImage, required File coverImage, required CancelToken cancelToken});
  Future<Either<Failure,List<String>>> getPartitionBrandsNames({required String partitionId,required CancelToken cancelToken});
  Future<Either<Failure, bool>> checkIfBrandNameExists({required String brandName, required CancelToken cancelToken});
  Future<Either<Failure,List<String>>> getPartitionBrandsEmails({required String partitionId,required CancelToken cancelToken});
  Future<Either<Failure, bool>> checkIfBrandEmailExists({required String brandEmail, required CancelToken cancelToken});
  Future<Either<Failure,List<String>>> getPartitionBrandsPhones({required String partitionId,required CancelToken cancelToken});
  Future<Either<Failure, bool>> checkIfBrandPhoneExists({required String brandPhone, required CancelToken cancelToken});
}