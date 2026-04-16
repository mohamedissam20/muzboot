import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../network/like_and_unlike_helper.dart';

class LikeAndDislikeRemoteDataSourceImplementation
    implements LikeAndDislikeRemoteDataSourceAbstraction {
  final LikeAndUnlikeHelper likeAndUnlikeHelper;

  const LikeAndDislikeRemoteDataSourceImplementation({
    required this.likeAndUnlikeHelper,
  });

  @override
  Future<Unit> like({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await likeAndUnlikeHelper.like(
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
    final Either<Failure, Unit> result = await likeAndUnlikeHelper.unlike(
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
