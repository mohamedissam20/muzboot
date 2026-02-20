import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';

abstract class BrandsRepositoryAbstraction{
  Future<Either<Failure,List<BrandEntity>>> getBrands({required String? accessToken,required String partitionId,required CancelToken cancelToken,});
}