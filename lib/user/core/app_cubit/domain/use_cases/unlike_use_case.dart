import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../failures/failure.dart';
import '../repository_abstraction/like_and_dislike_repository_abstraction.dart';

class UnlikeUseCase {
  final LikeAndDislikeRepositoryAbstraction repositoryAbstraction;
  const UnlikeUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.unlike(
    userId: userId,
    itemId: itemId,
    cancelToken: cancelToken,
  );
}
