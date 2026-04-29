import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';

import '../../../../error/app_error.dart';
import '../../../item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class LikeUseCase {
  final LikeAndDislikeRepositoryAbstraction repositoryAbstraction;
  const LikeUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, Unit>> call({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.like(
    userId: userId,
    item: item,
    cancelToken: cancelToken,
  );
}
