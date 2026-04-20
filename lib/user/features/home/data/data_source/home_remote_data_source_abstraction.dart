import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../domain/entities/banners_with_real_offer_values.dart';
import '../models/partition_model.dart';

abstract class HomeRemoteDataSourceAbstraction {
  Future<Either<AppError, List<BannersWithRealOfferValues>>> getBanners({
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<RealValuesAbstractClass>>> getTopRated({
    required CancelToken cancelToken,
  });

  Future<Either<AppError, List<PartitionModel>>> getPartitions({
    required CancelToken cancelToken,
  });
}
