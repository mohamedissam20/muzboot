import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';

abstract class BrandsRemoteDataSourceAbstraction {
  Future<Either<Failure, List<BrandModel>>> getBrands({
    required String partitionId,
    required CancelToken cancelToken,
  });
}
