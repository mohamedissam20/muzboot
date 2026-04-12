import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/network/like_helper.dart';
import 'package:shopping/user/core/app_cubit/network/unlike_helper.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';

class LikeAndDislikeRemoteDataSourceImplementation
    implements LikeAndDislikeRemoteDataSourceAbstraction {
  final LikeHelper likeHelper;
  final UnlikeHelper unlikeHelper;

  const LikeAndDislikeRemoteDataSourceImplementation({
    required this.likeHelper,
    required this.unlikeHelper,
  });

  @override
  Future<Unit> like({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await likeHelper.like(
      accessToken: accessToken,
      userId: userId,
      item: item,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> unlike({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await unlikeHelper.unlike(
      accessToken: accessToken,
      userId: userId,
      item: item,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
