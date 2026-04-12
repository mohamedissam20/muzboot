import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/home/network/home_helper.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_model.dart';

class HomeRemoteDataSourceImplementation
    implements HomeRemoteDataSourceAbstraction {
  final HomeHelper homeHelper;

  HomeRemoteDataSourceImplementation({required this.homeHelper});

  @override
  Future<List<BannersWithRealOfferValues>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<BannersWithRealOfferValues>> result =
        await homeHelper.getBanners(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<BannersWithRealOfferValues> bannersList) => bannersList,
    );
  }

  @override
  Future<List<PartitionModel>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<PartitionModel>> result = await homeHelper
        .getPartitions(accessToken: accessToken, cancelToken: cancelToken);

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<PartitionModel> partitionsList) => partitionsList,
    );
  }

  @override
  Future<List<RealValuesAbstractClass>> getTopRated({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<RealValuesAbstractClass>> result =
        await homeHelper.getTopRated(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<RealValuesAbstractClass> topRatedList) => topRatedList,
    );
  }
}
