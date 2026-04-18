import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';

abstract class BrandsRepositoryAbstraction {
  Future<Either<Failure, List<BrandEntity>>> getBrands({
    required String partitionId,
    required CancelToken cancelToken,
  });
}
