import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';

import '../../../../error/app_error.dart';
import '../../../item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class LikeAndDislikeRepositoryImplementation implements LikeAndDislikeRepositoryAbstraction {
  final LikeAndDislikeRemoteDataSourceAbstraction likeAndDislikeRemoteDataSourceAbstraction;

  const LikeAndDislikeRepositoryImplementation({required this.likeAndDislikeRemoteDataSourceAbstraction});

  @override
  Future<Either<AppError, Unit>> like({required String userId, required RealValuesAbstractClass item, required CancelToken cancelToken}) async {
    final Either<AppError, Unit> result = await likeAndDislikeRemoteDataSourceAbstraction.like(userId: userId, item: item, cancelToken: cancelToken);
    return result.fold((AppError failure) => Left(failure), (Unit unit) => Right(unit));
  }

  @override
  Future<Either<AppError, Unit>> unlike({required String userId, required RealValuesAbstractClass item, required CancelToken cancelToken}) async {
    final Either<AppError, Unit> result = await likeAndDislikeRemoteDataSourceAbstraction.unlike(userId: userId, item: item, cancelToken: cancelToken);
    return result.fold((AppError failure) => Left(failure), (Unit unit) => Right(unit));
  }
}
