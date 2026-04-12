import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_entity.dart';
import '../../domain/repository_abstraction/home_repository_abstraction.dart';
import '../data_source/home_remote_data_source_abstraction.dart';

class HomeRepositoryImplementation implements HomeRepositoryAbstraction {
  final HomeRemoteDataSourceAbstraction homeRemoteDataSourceAbstraction;

  const HomeRepositoryImplementation({
    required this.homeRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, List<BannersWithRealOfferValues>>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<BannersWithRealOfferValues> result =
          await homeRemoteDataSourceAbstraction.getBanners(
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<PartitionEntity>>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<PartitionEntity> result = await homeRemoteDataSourceAbstraction
          .getPartitions(accessToken: accessToken, cancelToken: cancelToken);
      return Right(
        result
            .map(
              (partition) => PartitionEntity(
                partitionId: partition.partitionId,
                partitionName: partition.partitionName,
                partitionImage: partition.partitionImage,
              ),
            )
            .toList(),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<RealValuesAbstractClass>>> getTopRated({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<RealValuesAbstractClass> result =
          await homeRemoteDataSourceAbstraction.getTopRated(
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
