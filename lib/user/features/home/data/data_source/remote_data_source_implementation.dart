import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/network_services/get_partitions_helper.dart';
import 'package:shopping/shared/network_services/get_top_rated_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/user/features/home/data/data_source/remote_data_source_abstraction.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/network_services/get_banners_helper.dart';
import '../../../../../shared/shared_entities_and_models/banner/banner_model.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_model.dart';

class HomeRemoteDataSourceImplementation
    implements HomeRemoteDataSourceAbstraction {
  final GetBannersHelper getBannersHelper;
  final GetPartitionsHelper getPartitionsHelper;
  final GetTopRatedHelper getTopRatedHelper;

  HomeRemoteDataSourceImplementation({
    required this.getBannersHelper,
    required this.getPartitionsHelper,
    required this.getTopRatedHelper,
  });

  @override
  Future<List<BannerModel>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<BannerModel>> result = await getBannersHelper
        .getBanners(accessToken: accessToken, cancelToken: cancelToken);

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<BannerModel> bannersList) => bannersList,
    );
  }

  @override
  Future<List<PartitionModel>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<PartitionModel>> result =
        await getPartitionsHelper.getPartitions(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<PartitionModel> partitionsList) => partitionsList,
    );
  }

  @override
  Future<List<AddressHeadersAbstractClass>> getTopRated({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<AddressHeadersAbstractClass>> result =
        await getTopRatedHelper.getPartitions(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<AddressHeadersAbstractClass> topRatedList) => topRatedList,
    );
  }
}
