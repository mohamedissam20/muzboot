import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class LikeAndDislikeRepositoryImplementation
    implements LikeAndDislikeRepositoryAbstraction {
  final LikeAndDislikeRemoteDataSourceAbstraction
  likeAndDislikeRemoteDataSourceAbstraction;

  const LikeAndDislikeRepositoryImplementation({
    required this.likeAndDislikeRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> like({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await likeAndDislikeRemoteDataSourceAbstraction.like(
        userId: userId,
        item: item,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> unlike({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await likeAndDislikeRemoteDataSourceAbstraction
          .unlike(userId: userId, item: item, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
