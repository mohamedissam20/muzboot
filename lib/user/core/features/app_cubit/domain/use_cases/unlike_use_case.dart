import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../error/app_error.dart';
import '../../../item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import '../repository_abstraction/like_and_dislike_repository_abstraction.dart';

class UnlikeUseCase {
  final LikeAndDislikeRepositoryAbstraction repositoryAbstraction;
  const UnlikeUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, Unit>> call({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.unlike(
    userId: userId,
    item: item,
    cancelToken: cancelToken,
  );
}
