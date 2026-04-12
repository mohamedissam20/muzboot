import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_entity.dart';

abstract class HomeRepositoryAbstraction {
  Future<Either<Failure, List<BannersWithRealOfferValues>>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, List<RealValuesAbstractClass>>> getTopRated({
    required String? accessToken,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, List<PartitionEntity>>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  });
}

