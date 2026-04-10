import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

class LikeAndDislikeRepositoryImplementation
    implements LikeAndDislikeRepositoryAbstraction {
  final LikeAndDislikeRemoteDataSourceAbstraction
  likeAndDislikeRemoteDataSourceAbstraction;

  const LikeAndDislikeRepositoryImplementation({
    required this.likeAndDislikeRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> like({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await likeAndDislikeRemoteDataSourceAbstraction.like(
        accessToken: accessToken,
        userId: userId,
        item: item,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> unlike({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await likeAndDislikeRemoteDataSourceAbstraction
          .unlike(
            accessToken: accessToken,
            userId: userId,
            item: item,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
