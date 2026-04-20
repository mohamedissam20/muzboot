import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../domain/entities/banners_with_real_offer_values.dart';
import '../../domain/entities/partition_entity.dart';
import '../../domain/repository_abstraction/home_repository_abstraction.dart';
import '../data_source/home_remote_data_source_abstraction.dart';

class HomeRepositoryImplementation implements HomeRepositoryAbstraction {
  final HomeRemoteDataSourceAbstraction homeRemoteDataSourceAbstraction;

  const HomeRepositoryImplementation({
    required this.homeRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, List<BannersWithRealOfferValues>>> getBanners({
    required CancelToken cancelToken,
  }) {
    return homeRemoteDataSourceAbstraction.getBanners(cancelToken: cancelToken);
  }

  @override
  Future<Either<AppError, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  }) async {
    final result = await homeRemoteDataSourceAbstraction.getPartitions(
      cancelToken: cancelToken,
    );

    return result.map(
      (partitions) => partitions
          .map(
            (partition) => PartitionEntity(
              partitionId: partition.partitionId,
              partitionName: partition.partitionName,
              partitionImage: partition.partitionImage,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<Either<AppError, List<RealValuesAbstractClass>>> getTopRated({
    required CancelToken cancelToken,
  }) {
    return homeRemoteDataSourceAbstraction.getTopRated(
      cancelToken: cancelToken,
    );
  }
}
