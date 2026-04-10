import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brands/network/get_brands_helper.dart';
import 'package:shopping/user/features/brands/data/data_source/brands_remote_data_source_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_model.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';

class BrandsRemoteDataSourceImplementation
    implements BrandsRemoteDataSourceAbstraction {
  final GetBrandsHelper getBrandsHelper;
  const BrandsRemoteDataSourceImplementation({required this.getBrandsHelper});

  @override
  Future<List<BrandModel>> getBrands({
    required String? accessToken,
    required String partitionId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<BrandModel>> result = await getBrandsHelper
        .getBrands(
          accessToken: accessToken,
          partitionId: partitionId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<BrandModel> brandsList) => brandsList,
    );
  }
}
