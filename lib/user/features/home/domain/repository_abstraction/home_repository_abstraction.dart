import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../entities/banners_with_real_offer_values.dart';
import '../entities/partition_entity.dart';

abstract class HomeRepositoryAbstraction {
  Future<Either<AppError, List<BannersWithRealOfferValues>>> getBanners({
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<RealValuesAbstractClass>>> getTopRated({
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  });
}
