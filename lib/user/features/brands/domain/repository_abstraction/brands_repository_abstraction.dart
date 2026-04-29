import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';

abstract class BrandsRepositoryAbstraction {
  Future<Either<AppError, List<BrandEntity>>> getBrands({
    required String partitionId,
    required CancelToken cancelToken,
  });
}
