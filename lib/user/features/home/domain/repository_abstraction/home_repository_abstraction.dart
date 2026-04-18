import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import '../../../../core/failures/failure_abstract_class.dart';
import '../entities/banners_with_real_offer_values.dart';
import '../entities/partition_entity.dart';

abstract class HomeRepositoryAbstraction {
  Future<Either<Failure, List<BannersWithRealOfferValues>>> getBanners({
    required CancelToken cancelToken,
  });
  Future<Either<Failure, List<RealValuesAbstractClass>>> getTopRated({
    required CancelToken cancelToken,
  });
  Future<Either<Failure, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  });
}
