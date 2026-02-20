import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/user/features/brands/domain/repository_abstraction/brands_repository_abstraction.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../data_source/brands_remote_data_source_abstraction.dart';

class BrandsRepositoryImplementation implements BrandsRepositoryAbstraction{

  final BrandsRemoteDataSourceAbstraction brandsRemoteDataSourceAbstraction;
  const BrandsRepositoryImplementation({required this.brandsRemoteDataSourceAbstraction});

  @override
  Future<Either<Failure, List<BrandEntity>>> getBrands({required String? accessToken, required String partitionId, required CancelToken cancelToken}) async {
    try{
      final List<BrandEntity> result = await brandsRemoteDataSourceAbstraction.getBrands(accessToken: accessToken,partitionId:partitionId,cancelToken: cancelToken);
      return Right(result.map((brand)=> BrandEntity(brandName: brand.brandName, brandImage: brand.brandImage)).toList());
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}