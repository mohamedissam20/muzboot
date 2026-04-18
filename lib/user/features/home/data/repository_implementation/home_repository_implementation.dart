import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../../../core/failures/failure_mapper.dart';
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
  Future<Either<Failure, List<BannersWithRealOfferValues>>> getBanners({
    required CancelToken cancelToken,
  }) async {
    try {
      final List<BannersWithRealOfferValues> result =
          await homeRemoteDataSourceAbstraction.getBanners(
            cancelToken: cancelToken,
          );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  }) async {
    try {
      final List<PartitionEntity> result = await homeRemoteDataSourceAbstraction
          .getPartitions(cancelToken: cancelToken);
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
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, List<RealValuesAbstractClass>>> getTopRated({
    required CancelToken cancelToken,
  }) async {
    try {
      final List<RealValuesAbstractClass> result =
          await homeRemoteDataSourceAbstraction.getTopRated(
            cancelToken: cancelToken,
          );
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
